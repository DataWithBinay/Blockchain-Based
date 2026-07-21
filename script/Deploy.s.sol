// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/AgricultureSubsidy.sol";

contract DeployAgricultureSubsidy is Script {

    function run() external {

        vm.startBroadcast();

        new AgricultureSubsidy();

        vm.stopBroadcast();

    }
}