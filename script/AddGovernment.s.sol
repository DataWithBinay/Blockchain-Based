// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "forge-std/Script.sol";
import "../src/AgricultureSubsidy.sol";

contract AddGovernment is Script {
    function run(address _contractAddress, address _newGovernment) external {
        AgricultureSubsidy subsidy = AgricultureSubsidy(_contractAddress);

        vm.startBroadcast();
        subsidy.addGovernment(_newGovernment);
        vm.stopBroadcast();
    }
}
