// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title IPancakeFactory
/// @notice PancakeSwap 工厂合约接口，定义了创建和查询交易对的核心功能。
/// @dev PancakeSwap 是基于 AMM 模型的去中心化交易所（DEX）。该接口允许开发者与 PancakeSwap 工厂交互，
///      包括创建交易对、查询交易对地址，以及获取初始化代码哈希（用于地址预测）。
interface IPancakeFactory {
    /**
     * @notice 返回交易对合约的初始化代码哈希。
     * @dev 该哈希值是通过 `keccak256` 计算得出的，通常用于通过 `CREATE2` 预测交易对地址。
     *      预测公式：address = keccak256(0xff ++ factory ++ salt ++ keccak256(init_code))[12:]
     *      其中：
     *      - factory: 工厂合约地址
     *      - salt: tokenA 和 tokenB 的排序组合
     *      - init_code: 交易对合约的初始化代码
     * @return bytes32 初始化代码哈希
     */
    function INIT_CODE_HASH() external view returns (bytes32);

    /**
     * @notice 查询两个代币的交易对地址。
     * @dev 如果交易对尚未创建，则返回 `address(0)`。
     * @param tokenA 代币 A 的地址
     * @param tokenB 代币 B 的地址
     * @return pair 交易对合约的地址（如果存在），否则为 `address(0)`
     */
    function getPair(address tokenA, address tokenB) external view returns (address pair);

    /**
     * @notice 创建两个代币的交易对。
     * @dev 交易对的地址由工厂合约通过 `CREATE2` 创建，地址的生成依赖于 `INIT_CODE_HASH` 和代币地址的排序。
     *      如果交易对已存在，则调用该函数会失败。
     * @param tokenA 代币 A 的地址
     * @param tokenB 代币 B 的地址
     * @return pair 新创建的交易对合约地址
     */
    function createPair(address tokenA, address tokenB) external returns (address pair);
}