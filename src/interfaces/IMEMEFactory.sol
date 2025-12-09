// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title IMEMEFactory
/// @notice Factory 接口，用于部署 MEME 代币合约并预测部署地址
/// @dev 实现应负责：权限控制（谁可 deploy）、事件发出、以及与 predictTokenAddress 保持一致的地址派生逻辑
interface IMEMEFactory {
    /// -----------------------------------------------------------------------
    /// Errors
    /// -----------------------------------------------------------------------
    /// @notice 当调用者没有部署权限时抛出
    error UnauthorizedDeployer();

    /// -----------------------------------------------------------------------
    /// Events
    /// -----------------------------------------------------------------------
    /**
     * @notice 当工厂成功部署一个代币合约时触发
     * @param token 部署后代币合约地址
     * @param name 代币名称
     * @param symbol 代币符号
     * @param totalSupply 初始总供应量（部署时 mint 给指定接收方或合约内处理）
     * @param deployer 发起部署的地址
     */
    event TokenDeployed(
        address indexed token,
        string name,
        string symbol,
        uint256 totalSupply,
        address indexed deployer
    );

    /// -----------------------------------------------------------------------
    /// External Functions
    /// -----------------------------------------------------------------------
    /**
     * @notice 部署一个新的代币合约并返回部署地址
     * @dev 实现可能使用 CREATE2/CREATE，需确保与 predictTokenAddress 的计算一致。
     *      实现应对调用者权限进行校验（否则 revert UnauthorizedDeployer）。
     * @param name 代币名称（constructor 参数）
     * @param symbol 代币符号（constructor 参数）
     * @param totalSupply 初始铸造总量（constructor 或后续 mint 逻辑使用）
     * @param timestamp 可选的时间戳参数，用于构造唯一 salt/输入以影响地址派生
     * @param nonce 可选的序号/随机数，用于构造唯一 salt/输入以影响地址派生
     * @return address 部署后的代币合约地址
     */
    function deployToken(
        string memory name,
        string memory symbol,
        uint256 totalSupply,
        uint256 timestamp,  
        uint256 nonce
    ) external returns (address);

    /**
     * @notice 在实际部署前预测代币合约的地址（只读，不产生链上状态变更）
     * @dev 预测逻辑必须与 deployToken 使用的部署方法（CREATE2 salt、部署者地址、bytecode hash、构造参数等）保持一致，
     *      否则预测地址将不准确。常用于前端显示即将生成的地址或做链下校验。
     * @param name 代币名称（用于影响构造 bytecode/参数哈希的输入）
     * @param symbol 代币符号
     * @param totalSupply 初始总供应量
     * @param owner 预期的代币所有者/接收初始 token 的地址（如果部署时需要）
     * @param timestamp 与 deployToken 一致的时间戳输入
     * @param nonce 与 deployToken 一致的 nonce 输入
     * @return address 预测的合约地址（基于实现的地址派生策略）
     */
    function predictTokenAddress(
        string memory name,
        string memory symbol,
        uint256 totalSupply,
        address owner,
        uint256 timestamp,
        uint256 nonce
    ) external view returns (address);
}