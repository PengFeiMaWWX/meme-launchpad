// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IVestingParams} from "./IVestingParams.sol";

/// @title IMEMEVesting
/// @notice 定义与代币归属（Vesting）相关的接口，包括创建归属计划、领取代币、查询状态和紧急操作。
/// @dev 实现应确保归属计划的安全性、线性释放逻辑的正确性，以及管理员权限的严格控制。
interface IMEMEVesting is IVestingParams {
    /// -----------------------------------------------------------------------
    /// Errors
    /// -----------------------------------------------------------------------
    /// @notice 提供的参数无效
    error InvalidParameters();

    /// @notice 提供的地址参数无效（如零地址）
    error InvalidAddressParameters();

    /// @notice 提供的数组长度参数无效
    error InvalidLengthParameters();

    /// @notice 提供的金额参数无效（如为零或超出限制）
    error InvalidAmountParameters();

    /// @notice 当前没有可领取的金额
    error NoClaimableAmount();

    /// @notice 指定的归属计划未找到
    error ScheduleNotFound();

    /// @notice 指定的归属计划已被撤销
    error ScheduleRevoked();

    /// @notice 合约余额不足，无法完成操作
    error InsufficientBalance();

    /// @notice 调用者未被授权执行该操作
    error Unauthorized();

    /// @notice 提供的百分比参数无效
    error InvalidPercentage();

    /// -----------------------------------------------------------------------
    /// Structs
    /// -----------------------------------------------------------------------
    /**
     * @notice 定义线性释放的归属计划结构
     * @param totalAmount 归属计划的总金额
     * @param startTime 归属计划的开始时间（时间戳）
     * @param endTime 归属计划的结束时间（时间戳）
     * @param claimedAmount 已领取的金额
     * @param revoked 归属计划是否已被撤销
     * @param mode 归属模式（来自 IVestingParams）
     */
    struct VestingSchedule {
        uint256 totalAmount;
        uint256 startTime;
        uint256 endTime;
        uint256 claimedAmount;
        bool revoked;
        VestingMode mode;
    }

    /// -----------------------------------------------------------------------
    /// Events
    /// -----------------------------------------------------------------------
    /**
     * @notice 当创建新的归属计划时触发
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @param scheduleId 归属计划的唯一标识
     * @param amount 归属计划的总金额
     * @param startTime 归属计划的开始时间
     * @param endTime 归属计划的结束时间
     */
    event VestingScheduleCreated(
        address indexed token,
        address indexed beneficiary,
        uint256 scheduleId,
        uint256 amount,
        uint256 startTime,
        uint256 endTime
    );

    /**
     * @notice 当受益人成功领取代币时触发
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @param scheduleId 归属计划的唯一标识
     * @param amount 本次领取的金额
     */
    event TokensClaimed(
        address indexed token,
        address indexed beneficiary,
        uint256 scheduleId,
        uint256 amount
    );

    /**
     * @notice 当归属计划被撤销时触发
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @param scheduleId 归属计划的唯一标识
     * @param remainingAmount 撤销时剩余未解锁的金额
     */
    event VestingScheduleRevoked(
        address indexed token,
        address indexed beneficiary,
        uint256 scheduleId,
        uint256 remainingAmount
    );

    /**
     * @notice 当管理员紧急取回代币时触发
     * @param token 被取回的代币地址
     * @param beneficiary 受益人地址
     * @param amount 被取回的金额
     */
    event EmergencyWithdraw(
        address indexed token,
        address indexed beneficiary,
        uint256 amount
    );

    /// -----------------------------------------------------------------------
    /// Functions
    /// -----------------------------------------------------------------------
    /**
     * @notice 为指定受益人创建多个归属计划
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @param allocations 包含归属计划参数的数组
     * @return scheduleIds 创建的归属计划的唯一标识数组
     */
    function createVestingSchedules(address token, address beneficiary, VestingAllocation[] calldata allocations) external returns (uint256[] memory scheduleIds);

    /**
     * @notice 领取指定归属计划中已解锁的代币
     * @param token 归属计划的代币地址
     * @param scheduleId 归属计划的唯一标识
     * @return claimableAmount 本次领取的金额
     */
    function claim(address token, uint256 scheduleId) external returns (uint256 claimableAmount);

    /**
     * @notice 领取受益人所有归属计划中已解锁的代币
     * @param token 归属计划的代币地址
     * @return totalClaimed 本次领取的总金额
     */
    function claimAll(address token) external returns (uint256 totalClaimed);

    /**
     * @notice 查询指定归属计划的详细信息
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @param scheduleId 归属计划的唯一标识
     * @return 归属计划的详细信息
     */
    function getVestingSchedule(address token, address beneficiary, uint256 scheduleId) external view returns (VestingSchedule memory);

    /**
     * @notice 查询受益人的归属计划数量
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @return 归属计划的数量
     */
    function getVestingScheduleCount(address token, address beneficiary) external view returns (uint256);

    /**
     * @notice 查询指定归属计划中当前可领取的金额
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @param scheduleId 归属计划的唯一标识
     * @return 当前可领取的金额
     */
    function getClaimableAmount(address token, address beneficiary, uint256 scheduleId) external view returns (uint256);

    /**
     * @notice 查询受益人所有归属计划中当前可领取的总金额
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @return 当前可领取的总金额
     */
    function getTotalClaimableAmount(address token, address beneficiary) external view returns (uint256);

    /**
     * @notice 查询受益人所有归属计划的总归属金额、已领取金额和锁定金额
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @return vested 总归属金额
     * @return claimed 已领取金额
     * @return locked 锁定金额
     */
    function getTotalVestedAmount(address token, address beneficiary) external view returns (uint256 vested, uint256 claimed, uint256 locked);

    /**
     * @notice 撤销指定的归属计划
     * @param token 归属计划的代币地址
     * @param beneficiary 受益人地址
     * @param scheduleId 归属计划的唯一标识
     */
    function revokeVestingSchedule(address token, address beneficiary, uint256 scheduleId) external;

    /**
     * @notice 紧急取回合约中的代币
     * @param token 被取回的代币地址
     * @param amount 被取回的金额
     */
    function emergencyWithdrawToken(address token, uint256 amount) external;
}