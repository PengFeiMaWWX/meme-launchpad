// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title IMEMEDistributor
 * @notice Interface 定义了 MEMEDistributor 合约的对外 API 与事件/错误类型。
 * @dev 该接口不包含实现细节。实现应负责：
 *      - 管理并验证 Merkle 树（按 token + uid 维度保存 merkleRoot）
 *      - 接收并托管用户/第三方存入的代币或原生币（depositTokens）
 *      - 基于 Merkle 证明计算用户可领取金额并完成转账（verify / claim）
 *      - 发出相应事件以便链上审计（Claimed/Verified/TokensDeposited/SetMerkleRoot）
 */
interface IMEMEDistributor {
    /// -----------------------------------------------------------------------
    /// Errors
    /// -----------------------------------------------------------------------
    /// @notice 提供的 Merkle 证明无效（不匹配已设置的 merkle root 或路径错误）
    error InvalidMerkleProof();

    /// @notice 提供了不合规的代币地址（例如零地址或不被允许的代币）
    error InvalidTokenAddress();

    /// @notice 提供的金额参数无效（如为零或超出预期范围）
    error InvalidAmount();

    /// @notice 在内部转账期间，期望的转账金额与实际转账金额不匹配
    error TransferAmountMismatch();

    /// @notice 当前没有可领取的代币
    error NoTokensToClaim();

    /// @notice 在尝试读取或使用 merkleRoot 前，该 merkleRoot 尚未设置
    error MerkleRootNotSet();

    /// @notice 传入的 receipt（凭证）无效或已作废
    error InvalidReceipt();

    /// @notice 转账原生代币（ETH）时失败（例如 send/transfer 调用失败）
    error TransferNativeTokenFailed();

    /// -----------------------------------------------------------------------
    /// Events
    /// -----------------------------------------------------------------------
    /**
     * @notice 当用户成功领取时触发
     * @param user 原始索赔用户地址（在 merkle 树中对应的用户）
     * @param token 被领取的代币地址（zero address 表示原生代币，具体语义由实现决定）
     * @param uid 标识这次分发批次/活动的唯一 id（用作 merkleRoot 的键）
     * @param receiver 实际接收资金的地址（可能与 user 不同，允许代领）
     * @param amount 实际转出的金额
     */
    event Claimed(
        address indexed user,
        address indexed token,
        bytes32 indexed uid,
        address receiver,
        uint256 amount
    );

    /**
     * @notice 当对某个用户的可领取金额进行验证时触发（不一定伴随转账）
     * @param user 在 merkle 树中声明的用户地址
     * @param token 申领的代币地址
     * @param uid 分发批次 id
     * @param amountClaimable 经过验证后可领取的金额
     */
    event Verified(
        address indexed user,
        address indexed token,
        bytes32 indexed uid,
        uint256 amountClaimable
    );

    /**
     * @notice 当为某 token + uid 设置或更新 Merkle root 时触发
     * @param token 关联的代币地址
     * @param uid 分发批次 id
     * @param merkleRoot 新设置的 Merkle 根
     */
    event SetMerkleRoot(
        address indexed token,
        bytes32 indexed uid,
        bytes32 indexed merkleRoot
    );

    /**
     * @notice 当用户或第三方向合约存入代币/原生币用于后续分发时触发
     * @param user 发起存款的地址（tx.origin 或 msg.sender，依实现而定）
     * @param recipient 用于哪位最终受益人的记录（可能是声明接收者或分发主体）
     * @param token 存入的代币地址
     * @param amount 存入的数量
     */
    event TokensDeposited(
        address indexed user,
        address indexed recipient,
        address indexed token,
        uint256 amount
    );

    /// -----------------------------------------------------------------------
    /// External Functions — Deposits
    /// -----------------------------------------------------------------------
    /**
     * @notice 向合约存入代币或原生币，用于后续的分发/领取。
     * @dev payable 表示实现可以支持原生币（ETH）存入；ERC20 存入通常伴随提前 approve + transferFrom。
     * @param tokenAddress 目标代币地址（实现可定义 zero address 表示原生币）
     * @param recipient 该笔存款归属的受益人（用于内部会计或映射）
     * @param amount 存入金额（对于原生币，等于 msg.value，具体行为由实现校验）
     */
    function depositTokens(address tokenAddress, address recipient, uint256 amount) external payable;

    /// -----------------------------------------------------------------------
    /// External Functions — Claim / Verify
    /// -----------------------------------------------------------------------
    /**
     * @notice 用户或代领方提交 Merkle 证明以领取指定批次（uid）上的代币。
     * @dev 实现需：验证证明 -> 计算已领取/可领取差额 -> 执行转账 -> 发出 Claimed 事件。
     * @param tokenAddress 要领取的代币地址
     * @param uid 分发批次唯一标识，用于查找对应的 merkleRoot
     * @param receiver 实际接收资金的地址（允许与证明中 user 不同）
     * @param totalAccrued 用户在该批次中累积的总应得金额（leaf 中声明的值）
     * @param proof Merkle 证明（路径哈希数组）
     * @return amountOut 本次实际转出的金额
     */
    function claim(
        address tokenAddress,
        bytes32 uid,
        address receiver,
        uint256 totalAccrued,
        bytes32[] calldata proof
    ) external returns (uint256 amountOut);

    /**
     * @notice 在已通过 verify 逻辑并记录可领取金额后，直接根据记录执行领取（免除再次提交证明）。
     * @dev 用于分两步走的领取流程：先 verify（离链或链上验证并记录），后 claimVerified 领取。
     * @param tokenAddress 要领取的代币地址
     * @param uid 分发批次 id
     * @param receiver 实际接收资金的地址
     * @return amountOut 本次实际转出的金额
     */
    function claimVerified(address tokenAddress, bytes32 uid, address receiver) external returns (uint256 amountOut);

    /**
     * @notice 验证给定用户在指定批次中的可领取总额（基于 Merkle 证明），但不执行转账。
     * @dev 返回的 amountClaimable 可用于后续调用 claimVerified 或作为前端显示。
     * @param tokenAddress 要验证的代币地址
     * @param uid 分发批次 id
     * @param user 在 Merkle 树中声明的用户地址
     * @param totalAccrued 用户在该批次中累积的总应得金额（leaf 中的声明）
     * @param proof Merkle 证明
     * @return amountClaimable 验证后可领取的金额（通常为 totalAccrued - 已领取部分）
     */
    function verify(
        address tokenAddress,
        bytes32 uid,
        address user,
        uint256 totalAccrued,
        bytes32[] calldata proof
    ) external returns (uint256 amountClaimable);

    /// -----------------------------------------------------------------------
    /// Admin / Configuration
    /// -----------------------------------------------------------------------
    /**
     * @notice 设置或更新指定 token + uid 对应的 Merkle 根（仅限有权限的管理者调用，具体权限由实现控制）。
     * @param tokenAddress 关联的代币地址
     * @param uid 分发批次 id（用于区分不同活动/快照）
     * @param newMerkleRoot 要设置的 Merkle 根
     */
    function setMerkleRoot(address tokenAddress, bytes32 uid, bytes32 newMerkleRoot) external;
}