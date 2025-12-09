// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title IPancakePair
/// @notice PancakeSwap 交易对（Pair）合约接口，定义了流动性管理、代币交换和储备查询的核心功能。
/// @dev 每个交易对合约管理两个代币的流动性，并支持 ERC-20 标准功能（LP Token）。
interface IPancakePair {
    /// -----------------------------------------------------------------------
    /// Events
    /// -----------------------------------------------------------------------
    /**
     * @notice 当用户授权代币使用时触发
     * @param owner 授权者地址
     * @param spender 被授权者地址
     * @param value 授权的代币数量
     */
    event Approval(address indexed owner, address indexed spender, uint value);

    /**
     * @notice 当代币转账时触发
     * @param from 转出地址
     * @param to 转入地址
     * @param value 转账的代币数量
     */
    event Transfer(address indexed from, address indexed to, uint value);

    /**
     * @notice 当流动性被添加时触发
     * @param sender 添加流动性的地址
     * @param amount0 添加的 token0 数量
     * @param amount1 添加的 token1 数量
     */
    event Mint(address indexed sender, uint amount0, uint amount1);

    /**
     * @notice 当流动性被移除时触发
     * @param sender 移除流动性的地址
     * @param amount0 移除的 token0 数量
     * @param amount1 移除的 token1 数量
     * @param to 接收移除代币的地址
     */
    event Burn(address indexed sender, uint amount0, uint amount1, address indexed to);

    /**
     * @notice 当代币交换时触发
     * @param sender 发起交换的地址
     * @param amount0In 输入的 token0 数量
     * @param amount1In 输入的 token1 数量
     * @param amount0Out 输出的 token0 数量
     * @param amount1Out 输出的 token1 数量
     * @param to 接收交换代币的地址
     */
    event Swap(
        address indexed sender,
        uint amount0In,
        uint amount1In,
        uint amount0Out,
        uint amount1Out,
        address indexed to
    );

    /**
     * @notice 当池的储备同步时触发
     * @param reserve0 当前的 token0 储备
     * @param reserve1 当前的 token1 储备
     */
    event Sync(uint112 reserve0, uint112 reserve1);

    /// -----------------------------------------------------------------------
    /// ERC-20 标准功能
    /// -----------------------------------------------------------------------
    function name() external pure returns (string memory);
    function symbol() external pure returns (string memory);
    function decimals() external pure returns (uint8);
    function totalSupply() external view returns (uint);
    function balanceOf(address owner) external view returns (uint);
    function allowance(address owner, address spender) external view returns (uint);
    function approve(address spender, uint value) external returns (bool);
    function transfer(address to, uint value) external returns (bool);
    function transferFrom(address from, address to, uint value) external returns (bool);

    /// -----------------------------------------------------------------------
    /// EIP-2612 Permit 功能
    /// -----------------------------------------------------------------------
    /**
     * @notice 返回 EIP-2612 的域分隔符（Domain Separator）
     * @return bytes32 域分隔符
     */
    function DOMAIN_SEPARATOR() external view returns (bytes32);

    /**
     * @notice 返回 EIP-2612 的 Permit 类型哈希
     * @return bytes32 Permit 类型哈希
     */
    function PERMIT_TYPEHASH() external pure returns (bytes32);

    /**
     * @notice 返回指定地址的当前 nonce 值
     * @param owner 地址
     * @return uint 当前的 nonce 值
     */
    function nonces(address owner) external view returns (uint);

    /**
     * @notice 执行 EIP-2612 的 Permit 授权
     * @param owner 授权者地址
     * @param spender 被授权者地址
     * @param value 授权的代币数量
     * @param deadline 授权的截止时间
     * @param v 签名 v 值
     * @param r 签名 r 值
     * @param s 签名 s 值
     */
    function permit(address owner, address spender, uint value, uint deadline, uint8 v, bytes32 r, bytes32 s) external;

    /// -----------------------------------------------------------------------
    /// 流动性管理
    /// -----------------------------------------------------------------------
    /**
     * @notice 返回最小流动性值
     * @return uint 最小流动性值
     */
    function MINIMUM_LIQUIDITY() external pure returns (uint);

    /**
     * @notice 返回工厂合约地址
     * @return address 工厂合约地址
     */
    function factory() external view returns (address);

    /**
     * @notice 返回交易对的 token0 地址
     * @return address token0 地址
     */
    function token0() external view returns (address);

    /**
     * @notice 返回交易对的 token1 地址
     * @return address token1 地址
     */
    function token1() external view returns (address);

    /**
     * @notice 返回当前的储备量和最后更新的区块时间戳
     * @return reserve0 token0 的储备量
     * @return reserve1 token1 的储备量
     * @return blockTimestampLast 最后更新的区块时间戳
     */
    function getReserves() external view returns (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast);

    /**
     * @notice 返回 token0 的累计价格
     * @return uint 累计价格
     */
    function price0CumulativeLast() external view returns (uint);

    /**
     * @notice 返回 token1 的累计价格
     * @return uint 累计价格
     */
    function price1CumulativeLast() external view returns (uint);

    /**
     * @notice 返回最后一次更新时的 k 值（储备乘积）
     * @return uint k 值
     */
    function kLast() external view returns (uint);

    /**
     * @notice 添加流动性
     * @param to 接收流动性份额的地址
     * @return liquidity 铸造的流动性份额
     */
    function mint(address to) external returns (uint liquidity);

    /**
     * @notice 移除流动性
     * @param to 接收代币的地址
     * @return amount0 移除的 token0 数量
     * @return amount1 移除的 token1 数量
     */
    function burn(address to) external returns (uint amount0, uint amount1);

    /**
     * @notice 执行代币交换
     * @param amount0Out 输出的 token0 数量
     * @param amount1Out 输出的 token1 数量
     * @param to 接收代币的地址
     * @param data 附加数据（可选）
     */
    function swap(uint amount0Out, uint amount1Out, address to, bytes calldata data) external;

    /**
     * @notice 提取多余的代币
     * @param to 接收代币的地址
     */
    function skim(address to) external;

    /**
     * @notice 同步池的储备
     */
    function sync() external;

    /**
     * @notice 初始化交易对
     * @param token0 token0 地址
     * @param token1 token1 地址
     */
    function initialize(address token0, address token1) external;
}