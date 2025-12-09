// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol"; // Foundry 提供的脚本工具和调试 console（本文件未使用 console）
import {Counter} from "../src/Counter.sol"; // 待部署的合约

contract CounterScript is Script {
    // 已部署的 Counter 合约实例地址（公开便于在测试/脚本中读取）
    Counter public counter;


    // 可选的初始化钩子：在 run 前执行（此处留空，可用于设置测试前置状态）
    function setUp() public {}

    // 脚本入口：通过 vm.startBroadcast/stopBroadcast 将部署操作作为链上交易发送
    function run() public {
        // 开始广播：后续合约部署/调用将被作为外部交易发送（使用 Foundry 配置的秘钥）
        vm.startBroadcast();

        // 部署一个新的 Counter 合约
        counter = new Counter();

        // 结束广播：停止将后续操作广播为链上交易
        vm.stopBroadcast();
    }
}