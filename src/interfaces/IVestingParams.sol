// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title IVestingParams
/// @notice 定义与代币归属（Vesting）相关的参数结构和模式。
/// @dev 该接口主要用于描述归属计划的配置，包括归属模式、归属金额、开始时间和持续时间。
interface IVestingParams {
    /// -----------------------------------------------------------------------
    /// Enums
    /// -----------------------------------------------------------------------
    /**
     * @notice 归属模式枚举，定义了代币归属的不同释放方式。
     * @dev 实现方需根据归属模式选择不同的释放逻辑。
     * @param BURN 未领取的代币将被销毁。
     * @param CLIFF 代币在特定时间点（Cliff 时间）后一次性释放。
     * @param LINEAR 代币按线性方式逐步释放。
     */
    enum VestingMode {
        BURN,   // 未领取的代币将被销毁
        CLIFF,  // 在 Cliff 时间后一次性释放
        LINEAR  // 按线性方式逐步释放
    }

    /// -----------------------------------------------------------------------
    /// Structs
    /// -----------------------------------------------------------------------
    /**
     * @notice 归属分配结构，描述单个归属计划的参数。
     * @dev 该结构用于定义归属计划的核心配置。
     * @param amount 归属计划的总金额（单位：代币数量）。
     * @param launchTime 归属计划的开始时间（时间戳，单位：秒）。
     * @param duration 归属计划的持续时间（单位：秒）。
     * @param mode 归属模式（见 VestingMode 枚举）。
     */
    struct VestingAllocation {
        uint256 amount;       // 归属计划的总金额
        uint256 launchTime;   // 归属计划的开始时间（时间戳）
        uint256 duration;     // 归属计划的持续时间（秒）
        VestingMode mode;     // 归属模式（BURN, CLIFF, LINEAR）
    }
}