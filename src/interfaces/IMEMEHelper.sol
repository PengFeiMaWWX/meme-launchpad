// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./IMEMECore.sol";

/// @title IMEMEHelper
/// @notice 辅助接口：封装与 MEME bonding curve 定价、手续费计算、流动性添加与配对查询相关的纯/视图/外部操作。
/// @dev 实现应保持对 BondingCurveParams 的一致解析，并保证在纯计算函数中不修改链上状态。
///      需要注意的是：
///        - 所有计算函数应明确说明精度与舍入策略（例如使用 1e18 基点表示比例）；
///        - 与代币/BNB 的实际转移有关的函数（如 addLiquidityV2）需处理 payable/transferFrom、批准（approve）与回退情况；
///        - 若存在手续费（feeRate），应明确其单位（如 basis points 或 1e18 精度）并在文档中注明。
interface IMEMEHelper {
    /// -----------------------------------------------------------------------
    /// Errors
    /// -----------------------------------------------------------------------
    /// @notice 给定的 bonding curve 参数不合法或不被支持
    error InvalidCurve();

    /// @notice 流动性不足以满足请求（例如池中代币/BNB 数量不足）
    error InsufficientLiquidity();

    /// @notice 提供的金额为零（不允许）
    error ZeroAmount();

    /// @notice 提供的地址为零地址（不允许）
    error ZeroAddress();

    /// -----------------------------------------------------------------------
    /// Pure / View — 价格与数量计算（不修改链上状态）
    /// -----------------------------------------------------------------------
    /**
     * @notice 根据 bonding curve 计算输入一定量 BNB（bnbIn）可兑换的代币数量（未扣除任何手续费）。
     * @dev 返回值的精度与合约统一约定（通常与代币的 decimals 或固定 1e18 精度对应）。
     *      实现需考虑曲线参数中可能的边界情况（如初始储备为 0）并在不合理时 revert InvalidCurve 或 ZeroAmount。
     * @param bnbIn 输入的 BNB（金额）
     * @param curve 绑定曲线参数（见 IMEMECore.BondingCurveParams）
     * @return tokenOut 可兑换到的代币数量（不含手续费）
     */
    function calculateTokenAmountOut(uint256 bnbIn, IMEMECore.BondingCurveParams memory curve) external pure returns (uint256);

    /**
     * @notice 根据 bonding curve 计算为了得到指定数量 tokenOut 的代币，用户需投入的 BNB 数量（不含手续费）。
     * @dev 实现应确保反向计算与 calculateTokenAmountOut 的数学关系一致（在可逆区域内误差可控）。
     * @param tokenOut 目标输出的代币数量
     * @param curve 绑定曲线参数
     * @return bnbRequired 需要投入的 BNB 数量
     */
    function calculateRequiredBNB(uint256 tokenOut, IMEMECore.BondingCurveParams memory curve) external pure returns (uint256);

    /**
     * @notice 在考虑手续费（feeRate）后，计算输入 bnbIn 可得到的代币数量，并返回净 BNB/手续费拆分信息。
     * @dev feeRate 的单位必须在实现与调用方之间约定（例如以万分之一表示或 1e18 精度）。返回值含义：
     *      - tokenOut: 根据净 BNB 执行兑换后得到的代币数量（用户实际可得）
     *      - netBNB: 扣除手续费后的实际用于兑换的 BNB
     *      - feeBNB: 被扣除作为手续费的 BNB
     * @param bnbIn 输入的 BNB 总额
     * @param curve 绑定曲线参数
     * @param feeRate 手续费比率
     * @return tokenOut 用户最终可得的代币数量
     * @return netBNB 用于兑换的净 BNB
     * @return feeBNB 扣除的手续费（BNB）
     */
    function calculateTokenAmountOutWithFee(uint256 bnbIn, IMEMECore.BondingCurveParams memory curve, uint256 feeRate) external pure returns (uint256 tokenOut, uint256 netBNB, uint256 feeBNB);

    /**
     * @notice 根据 bonding curve 计算当用户输入 tokenIn 时可兑换出的 BNB 数量（不含手续费）。
     * @param tokenIn 用户投入的代币数量
     * @param curve 绑定曲线参数
     * @return bnbOut 可兑换出的 BNB 数量
     */
    function calculateBNBAmountOut(uint256 tokenIn, IMEMECore.BondingCurveParams memory curve) external pure returns (uint256);

    /**
     * @notice 在考虑手续费（feeRate）后，计算输入 tokenIn 可兑换出的净 BNB 与手续费拆分。
     * @dev 返回值含义：
     *      - netBNB: 用户最终可接收的 BNB（扣除手续费）
     *      - feeBNB: 被扣除的手续费（BNB）
     * @param tokenIn 用户输入的代币数量
     * @param curve 绑定曲线参数
     * @param feeRate 手续费比率
     * @return netBNB 用户可得的净 BNB
     * @return feeBNB 被收取的手续费（BNB）
     */
    function calculateBNBAmountOutWithFee(uint256 tokenIn, IMEMECore.BondingCurveParams memory curve, uint256 feeRate) external pure returns (uint256 netBNB, uint256 feeBNB);

    /**
     * @notice 根据 bonding curve 获取当前价格（合约定义的 price 表示方式）。
     * @dev price 的具体定义（如 token/BNB 比率或每单位代币价格）需在实现中统一说明。
     * @param curve 绑定曲线参数
     * @return price 当前价格指标（单位与语义由实现定义）
     */
    function getPrice(IMEMECore.BondingCurveParams memory curve) external pure returns (uint256);

    /// -----------------------------------------------------------------------
    /// External / Payable — 流动性与配对查询（可能修改链上状态）
    /// -----------------------------------------------------------------------
    /**
     * @notice 向指定 token 的池添加流动性（BNB + token），并返回铸造的流动性份额（liquidity）。
     * @dev 函数可能为 payable（接受原生币/BNB）。实现细节需考虑：
     *      - 对 ERC20 token 的 transferFrom/approve 流程（调用方需先 approve contract 可转移 tokenAmount）；
     *      - 对接 AMM/内部池的流动性会计与最小流动性保护；
     *      - 当 bnbAmount 与 msg.value 不匹配时应 revert 或调整（以实现期望行为）；
     *      - 返回的 liquidity 单位与实现内的会计方式一致。
     * @param token 参与配对的 ERC20 代币地址
     * @param bnbAmount 提供的 BNB 金额（应等于或小于 msg.value，具体实现定义）
     * @param tokenAmount 提供的代币数量（调用方需事先 approve）
     * @return liquidity 铸造并分配给提供者的流动性份额
     */
    function addLiquidityV2(address token, uint256 bnbAmount, uint256 tokenAmount) external payable returns (uint256 liquidity);

    /**
     * @notice 返回指定代币对应的交易对/池地址（例如内部工厂或路由产生的 pair 地址）。
     * @param curve 绑定曲线参数（某些实现可能通过 curve 中参数定位不同池）
     * @return address 配对合约/池的地址（若不存在，则实现应返回 address(0) 或 revert，需在实现中明确）
     */
    function getPairAddress(address token) external view returns (address);
}