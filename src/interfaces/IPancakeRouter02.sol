// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title IPancakeRouter02
/// @notice PancakeSwap 路由器接口，定义了流动性管理和代币交换的核心功能。
/// @dev 路由器是用户与 PancakeSwap 交互的主要入口，支持 ETH 和 ERC-20 代币的流动性操作及多种交换模式。
interface IPancakeRouter02 {
    /// -----------------------------------------------------------------------
    /// 流动性管理
    /// -----------------------------------------------------------------------
    /**
     * @notice 添加流动性（ETH 和 ERC-20 代币组合）。
     * @dev 用户需要在调用前批准路由器合约转移 `amountTokenDesired` 数量的代币。
     * @param token ERC-20 代币地址
     * @param amountTokenDesired 用户希望提供的代币数量
     * @param amountTokenMin 用户愿意接受的最小代币数量（滑点保护）
     * @param amountETHMin 用户愿意接受的最小 ETH 数量（滑点保护）
     * @param deadline 交易的截止时间（时间戳）
     * @param optOutUserShare 是否选择退出用户份额（具体实现定义）
     * @return amountToken 实际添加的代币数量
     * @return amountETH 实际添加的 ETH 数量
     * @return liquidity 铸造的流动性份额
     */
    function addLiquidityETH(
        address token,
        uint amountTokenDesired,
        uint amountTokenMin,
        uint amountETHMin,
        uint deadline,
        bool optOutUserShare
    ) external payable returns (uint amountToken, uint amountETH, uint liquidity);

    /**
     * @notice 移除流动性（ETH 和 ERC-20 代币组合）。
     * @param token ERC-20 代币地址
     * @param liquidity 用户希望移除的流动性份额
     * @param amountTokenMin 用户愿意接受的最小代币数量（滑点保护）
     * @param amountETHMin 用户愿意接受的最小 ETH 数量（滑点保护）
     * @param to 接收代币和 ETH 的地址
     * @param deadline 交易的截止时间（时间戳）
     * @return amountToken 实际移除的代币数量
     * @return amountETH 实际移除的 ETH 数量
     */
    function removeLiquidityETH(
        address token,
        uint liquidity,
        uint amountTokenMin,
        uint amountETHMin,
        address to,
        uint deadline
    ) external returns (uint amountToken, uint amountETH);

    /// -----------------------------------------------------------------------
    /// 辅助功能
    /// -----------------------------------------------------------------------
    /**
     * @notice 返回 PancakeSwap 工厂合约地址。
     * @return address 工厂合约地址
     */
    function factory() external pure returns (address);

    /**
     * @notice 返回 WETH（包装 ETH）合约地址。
     * @return address WETH 合约地址
     */
    function WETH() external pure returns (address);

    /// -----------------------------------------------------------------------
    /// 路径计算
    /// -----------------------------------------------------------------------
    /**
     * @notice 计算给定输入代币数量的输出代币数量。
     * @param amountIn 输入代币数量
     * @param path 代币交换路径（地址数组）
     * @return amounts 每个路径节点的代币数量
     */
    function getAmountsOut(uint amountIn, address[] calldata path) external view returns (uint[] memory amounts);

    /**
     * @notice 计算给定输出代币数量所需的输入代币数量。
     * @param amountOut 输出代币数量
     * @param path 代币交换路径（地址数组）
     * @return amounts 每个路径节点的代币数量
     */
    function getAmountsIn(uint amountOut, address[] calldata path) external view returns (uint[] memory amounts);

    /// -----------------------------------------------------------------------
    /// 代币交换
    /// -----------------------------------------------------------------------
    /**
     * @notice 使用固定输入数量的代币进行交换（支持手续费代币）。
     * @param amountIn 输入代币数量
     * @param amountOutMin 用户愿意接受的最小输出代币数量（滑点保护）
     * @param path 代币交换路径（地址数组）
     * @param to 接收输出代币的地址
     * @param deadline 交易的截止时间（时间戳）
     */
    function swapExactTokensForTokensSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external;

    /**
     * @notice 使用固定输入的 ETH 进行交换（支持手续费代币）。
     * @param amountOutMin 用户愿意接受的最小输出代币数量（滑点保护）
     * @param path 代币交换路径（地址数组）
     * @param to 接收输出代币的地址
     * @param deadline 交易的截止时间（时间戳）
     */
    function swapExactETHForTokensSupportingFeeOnTransferTokens(
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external payable;

    /**
     * @notice 使用固定输入数量的代币交换为 ETH（支持手续费代币）。
     * @param amountIn 输入代币数量
     * @param amountOutMin 用户愿意接受的最小输出 ETH 数量（滑点保护）
     * @param path 代币交换路径（地址数组）
     * @param to 接收 ETH 的地址
     * @param deadline 交易的截止时间（时间戳）
     */
    function swapExactTokensForETHSupportingFeeOnTransferTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external;

    /**
     * @notice 使用固定输入数量的代币进行交换。
     * @param amountIn 输入代币数量
     * @param amountOutMin 用户愿意接受的最小输出代币数量（滑点保护）
     * @param path 代币交换路径（地址数组）
     * @param to 接收输出代币的地址
     * @param deadline 交易的截止时间（时间戳）
     * @return amounts 每个路径节点的代币数量
     */
    function swapExactTokensForTokens(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);

    /**
     * @notice 使用固定输出数量的代币进行交换。
     * @param amountOut 输出代币数量
     * @param amountInMax 用户愿意提供的最大输入代币数量（滑点保护）
     * @param path 代币交换路径（地址数组）
     * @param to 接收输出代币的地址
     * @param deadline 交易的截止时间（时间戳）
     * @return amounts 每个路径节点的代币数量
     */
    function swapTokensForExactTokens(
        uint amountOut,
        uint amountInMax,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);

    /**
     * @notice 使用固定输入的 ETH 进行交换。
     * @param amountOutMin 用户愿意接受的最小输出代币数量（滑点保护）
     * @param path 代币交换路径（地址数组）
     * @param to 接收输出代币的地址
     * @param deadline 交易的截止时间（时间戳）
     * @return amounts 每个路径节点的代币数量
     */
    function swapExactETHForTokens(
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external payable returns (uint[] memory amounts);

    /**
     * @notice 使用固定输出数量的代币交换为 ETH。
     * @param amountOut 输出 ETH 数量
     * @param amountInMax 用户愿意提供的最大输入代币数量（滑点保护）
     * @param path 代币交换路径（地址数组）
     * @param to 接收 ETH 的地址
     * @param deadline 交易的截止时间（时间戳）
     * @return amounts 每个路径节点的代币数量
     */
    function swapTokensForExactETH(
        uint amountOut,
        uint amountInMax,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);

    /**
     * @notice 使用固定输入数量的代币交换为 ETH。
     * @param amountIn 输入代币数量
     * @param amountOutMin 用户愿意接受的最小输出 ETH 数量（滑点保护）
     * @param path 代币交换路径（地址数组）
     * @param to 接收 ETH 的地址
     * @param deadline 交易的截止时间（时间戳）
     * @return amounts 每个路径节点的代币数量
     */
    function swapExactTokensForETH(
        uint amountIn,
        uint amountOutMin,
        address[] calldata path,
        address to,
        uint deadline
    ) external returns (uint[] memory amounts);

    /**
     * @notice 使用固定输出数量的 ETH 进行交换。
     * @param amountOut 输出代币数量
     * @param path 代币交换路径（地址数组）
     * @param to 接收输出代币的地址
     * @param deadline 交易的截止时间（时间戳）
     * @return amounts 每个路径节点的代币数量
     */
    function swapETHForExactTokens(
        uint amountOut,
        address[] calldata path,
        address to,
        uint deadline
    ) external payable returns (uint[] memory amounts);
}