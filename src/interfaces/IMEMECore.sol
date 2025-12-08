// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IVestingParams} from "./IVestingParams.sol";
import {IBondingCurveParams} from "./IBondingCurveParams.sol";

/// @title IMEMECore
/// @notice MEME 启动平台核心合约接口，定义代币创建、bonding-curve 买卖、毕业（添加流动性）及查询方法。
/// @dev 接口继承 IVestingParams 与 IBondingCurveParams，用于统一 vesting 与 bonding-curve 参数结构。
interface IMEMECore is IVestingParams, IBondingCurveParams {
    enum TokenStatus {
        NOT_CREATED,        // 尚未创建
        TRADING,           // 处于交易中（可买卖）
        PENDING_GRADUATION, // 待毕业（准备添加流动性）
        GRADUATED,         // 已毕业（已添加到 AMM）
        PAUSED,           // 已暂停（禁止交易）
        BLACKLISTED       // 已列入黑名单（禁止所有操作或特定操作）
    }

    // ------------------------
    // 自定义错误（节省 gas 的 revert 形式）
    // ------------------------
    error InvalidSigner();
    error RequestExpired();
    error RequestAlreadyProcessed();
    error InsufficientFee();
    error InvalidPair();
    error TokenNotTrading();
    error TokenNotLaunchedYet();
    error SlippageExceeded();
    error InvalidStatus();
    error Unauthorized();
    error InvalidCreatorParameters();
    error InvalidAmountParameters();
    error InvalidDurationParameters();
    error InvalidVestingParameters();
    error InvalidParameters();
    error InvalidSaleParameters();
    error InvalidInitialBuyPercentage();
    error TransactionExpired();
    error InvalidNativeAmount();
    error InsufficientBalance();
    error InsufficientMargin();
    error MarginReceiverNotSet();
    error InvalidPercentageBP();
    error InvalidPausedStatus();
    error InvalidBlackListedStatus();
    error ZeroAddress();

    // @notice TokenInfo 描述某个 token 的元信息与生命周期状态
    struct TokenInfo {
        address creator; // 代币创建者地址
        uint256 createdAt; // 代币创建时间戳
        uint256 totalSupply; // 代币总供应量
        uint256 launchTime; // 代币启动时间戳 （0 表示立即）
        TokenStatus status; // 代币当前状态
        address liquidityPool;  // LP address 如果已毕业，则为对应的 AMM LP 地址（否则为 address(0)）
    }

    // @notice CreateTokenParams 为代币创建请求的参数封装
    struct CreateTokenParams {
        string name;                    // Token name
        string symbol;                  // Token symbol 代币符号
        uint256 totalSupply;           // Total supply 总的供应量
        uint256 saleAmount;            // Token amount for sale 代币销售数量
        uint256 virtualBNBReserve;     // Initial virtual BNB reserve 初始虚拟BNB储备
        uint256 virtualTokenReserve;   // Initial virtual Token reserve 初始化虚拟代币储备
        uint256 launchTime;            // Launch time (0 means immediate) 启动时间（0表示立即）
        address creator;               // Creator address 代币创建者地址
        uint256 timestamp;             // Request timestamp 请求时间戳
        bytes32 requestId;             // Unique request ID 唯一请求ID
        uint256 nonce;                 // Nonce 防重放随机数
        uint256 initialBuyPercentage;  // Initial buy percentage in basis points (0-9990 = 0%-99.9%) 初始购买百分比，单位为基点（0-9990 = 0%-99.9%）
        uint256 marginBnb;              // Margin amount in BNB (wei) 保证金数量（wei）
        uint256 marginTime;             // Margin lock time (seconds)   保证金锁定时间（秒）
        VestingAllocation[] vestingAllocations; // Vesting allocations for initial buy 初始购买的归属分配
    }

    // ------------------------
    // 事件（事件设计用于链上可观测的关键操作）
    // ------------------------
    // 当新代币创建成功时触发
    event TokenCreated(
        address indexed token, 
        address indexed creator,
        string name,
        string symbol,
        uint256 totalSupply,
        bytes32 requestId
    );

    // 买入事件，记录买入量、费用与当前 bonding-curve 状态
    event TokenBought(
        address indexed token,
        address indexed buyer,
        uint256 bnbAmount,
        uint256 tokenAmount,
        uint256 tradingFee,
        uint256 virtualBNBReserve,
        uint256 virtualTokenReserve,
        uint256 availableTokens,
        uint256 collectedBNB
    );

    // 卖出事件，记录卖出量、费用与当前 bonding-curve 状态
    event TokenSold(
        address indexed token,
        address indexed seller,
        uint256 tokenAmount,
        uint256 bnbAmount,
        uint256 tradingFee,
        uint256 virtualBNBReserve,
        uint256 virtualTokenReserve,
        uint256 availableTokens,
        uint256 collectedBNB
    );
    // 毕业事件，记录添加流动性结果与当前代币状态
    event TokenGraduated(
        address indexed token,
        uint256 liquidityBNB,
        uint256 liquidityTokens,
        uint256 liquidityResult
    );
    // 代币状态变更事件
    event TokenStatusChanged(
        address indexed token,
        TokenStatus oldStatus,
        TokenStatus newStatus
    );

    event TokenPaused(address indexed token);
    event TokenUnpaused(address indexed token);
    event TokenBlacklisted(address indexed token);
    event TokenRemovedFromBlacklist(address indexed token);
    event CreatorFeeRedirected(address indexed to, address indexed platformFeeReceiver, uint256 amount);
    event PlatformFeeReceiverChanged(address indexed oldReceiver, address indexed newReceiver);
    event GraduateFeeReceiverChanged(address indexed oldReceiver, address indexed newReceiver);
    event FactoryChanged(address indexed oldFactory, address indexed newFactory);
    event HelperChanged(address indexed oldHelper, address indexed newHelper);
    event VestingChanged(address indexed oldVesting, address indexed newVesting);
    event MarginReceiverChanged(address indexed oldMarginReceiver, address indexed newMarginReceiver);
    event CreationFeeChanged(uint256 creationFee);
    event PreBuyFeeRateChanged(uint256 preBuyFeeRate);
    event TradingFeeRateChanged(uint256 tradingFeeRate);
    event GraduationFeeRatesChanged(uint256 platformRate, uint256 creatorRate);
    event MinLockTimeChanged(uint256 minLockTime);

    // 当创建时包含初始购买（initial buy）时触发，记录实际购买数量与消耗 BNB
    event TokenCreatedWithInitialBuy(
        address indexed token,
        address indexed creator,
        uint256 initialTokensPurchased,
        uint256 initialBNBSpent,
        uint256 actualPercentage
    );

    // 保证金存入事件（creator deposit margin）
    event MarginDeposited(
        address indexed token,
        address indexed creator,
        uint256 marginAmount,
        uint256 lockTime
    );

    // Event for vesting creation
    event VestingCreated(
        address indexed token,
        address indexed beneficiary,
        uint256 totalVestedAmount,
        uint256 scheduleCount
    );

    event XXXTokensBurned(address indexed token, uint256 amount);

    // Core functions
    /// @notice 创建代币请求（可携带签名与手续费），并返回部署后的 token 地址
    /// @dev data 应为 abi.encode(CreateTokenParams)，signature 用于验证请求来源与防篡改
    /// @param data ABI 编码的 CreateTokenParams
    /// @param signature 对 data 的签名（用于验证由授权 signer 发起）
    /// @return 部署的 token 合约地址
    function createToken(bytes calldata data, bytes calldata signature) external payable returns (address);
  
    /// @notice 使用 bonding-curve 买入代币（以原生币 BNB 支付）
    /// @param token 目标代币地址
    /// @param minTokenAmount 滑点保护：最少接受的 token 数量
    /// @param deadline 交易截止时间戳（防止重放/前置交易）
    function buy(address token, uint256 minTokenAmount, uint256 deadline) external payable;

    /// @notice 卖出指定数量代币以换取 BNB（通过 bonding-curve 价格）
    /// @param token 目标代币地址
    /// @param tokenAmount 要卖出的代币数量
    /// @param minBNBAmount 滑点保护：最少接受的 BNB 数量
    /// @param deadline 交易截止时间戳
    function sell(address token, uint256 tokenAmount, uint256 minBNBAmount, uint256 deadline) external;

    /// @notice 将 token 毕业到 AMM（添加流动性），通常由拥有相应权限的账户触发
    /// @param token 目标代币地址
    function graduateToken(address token) external;

    /// @notice 将 token 毕业到 AMM（添加流动性），通常由拥有相应权限的账户触发
    /// @param token 目标代币地址
    function pauseToken(address token) external;

    /// @notice 将某个 token 列入黑名单（设置状态为 BLACKLISTED）
    /// @param token 目标代币地址
    function blacklistToken(address token) external;

    // Query functions
    /// @notice 获取 token 的元信息（creator / createdAt / launchTime / status / liquidityPool）
    /// @param token 目标代币地址
    /// @return TokenInfo 结构体
    function getTokenInfo(address token) external view returns (TokenInfo memory);

    /// @notice 获取 token 对应的 bonding curve 参数（参见 IBondingCurveParams.BondingCurveParams）
    /// @param token 目标代币地址
    /// @return BondingCurveParams 结构体（包含 virtual reserves、k、availableTokens、collectedBNB）
    function getBondingCurve(address token) external view returns (BondingCurveParams memory);

    /// @notice 估算在当前 bonding curve 下，使用指定 BNB 能买到的 token 数量（不含手续费）
    /// @param token 目标代币地址
    /// @param bnbAmount 输入的 BNB（wei）
    /// @return tokenOut 预估可得的 token 数量
    function calculateBuyAmount(address token, uint256 bnbAmount) external view returns (uint256);

    /// @notice 同 calculateBuyAmount，但返回包含手续费拆分：tokenOut、netBNB（去手续费后的有效 BNB）、feeBNB（手续费）
    /// @param token 目标代币地址
    /// @param bnbAmount 输入的 BNB（wei）
    /// @return tokenOut 预估可得 token
    /// @return netBNB 去除手续费后的净 BNB（wei）
    /// @return feeBNB 手续费部分（wei）
    function calculateBuyAmountWithFee(address token, uint256 bnbAmount) external view returns (uint256 tokenOut, uint256 netBNB, uint256 feeBNB);

    /// @notice 估算卖出指定 tokenAmount 时，可从 bonding curve 中得到的 BNB（不含手续费）
    /// @param token 目标代币地址
    /// @param tokenAmount 要卖出的代币数量
    /// @return bnbOut 预估可得的 BNB（wei）
    function calculateSellReturn(address token, uint256 tokenAmount) external view returns (uint256);

    /// @notice 同 calculateSellReturn，但返回净 BNB 与手续费拆分
    /// @param token 目标代币地址
    /// @param tokenAmount 要卖出的代币数量
    /// @return netBNB 去手续费后的 BNB（wei）
    /// @return feeBNB 手续费（wei）
    function calculateSellReturnWithFee(address token, uint256 tokenAmount) external view returns (uint256 netBNB, uint256 feeBNB);
} 
