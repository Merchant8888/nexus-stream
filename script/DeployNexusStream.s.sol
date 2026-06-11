// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {NexusStream} from "../src/NexusStream.sol";
import {console} from "forge-std/console.sol";

contract DeployNexusStream is Script {
    function run() external {
        vm.startBroadcast();

        NexusStream nexus = new NexusStream();

        vm.stopBroadcast();

        console.log("=================================================");
        console.log("NexusStream deployed successfully!");
        console.log("Contract Address:", address(nexus));
        console.log("=================================================");
    }
}





