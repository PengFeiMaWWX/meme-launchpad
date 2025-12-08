// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IBondingCurveParams {
    struct BondingCurveParams {
        // 虚拟的 BNB 储备（wei），用于定价模型中作为 BNB 侧的储备量
        uint256 virtualBNBReserve;    // Virtual BNB reserve
        // 虚拟的 Token 储备（代币最小单位），用于定价模型中作为 Token 侧的储备量
        uint256 virtualTokenReserve;  // Virtual Token reserve
        // 常数乘积 k = virtualBNBReserve * virtualTokenReserve
        uint256 k;                    // Constant product k = virtualBNBReserve * virtualTokenReserve
        // 当前可供买入/出售的代币数量（代币最小单位），通常随售出/归还变动
        uint256 availableTokens;      // Available tokens for sale
        // 买入时累积的 BNB（wei），可用于毕业添加流动性、分发或提款
        uint256 collectedBNB;         // Collected BNB
    }
} 
