// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {NexusStream} from "../src/NexusStream.sol";

contract NexusStreamTest is Test {
    NexusStream public nexus;
    address client = makeAddr("client");
    address developer = makeAddr("developer");

    uint256 constant TOTAL_AMOUNT = 10 ether;
    uint256 constant DURATION = 30 days;

    function setUp() public {
        nexus = new NexusStream();
        vm.deal(client, 100 ether);
    }

    function test_CreateStream() public {
        vm.startPrank(client);
        bytes32 streamId = nexus.createStream{value: TOTAL_AMOUNT}(developer, DURATION);
        vm.stopPrank();

        (NexusStream.Stream memory stream, ) = nexus.getStream(streamId);
        
        assertEq(stream.client, client);
        assertEq(stream.developer, developer);
        assertEq(stream.totalAmount, TOTAL_AMOUNT);
        assertEq(stream.remainingFunds, TOTAL_AMOUNT);
        assertEq(stream.ratePerSecond, TOTAL_AMOUNT / DURATION);
    }

    function test_BalanceOfAndWithdraw() public {
        vm.startPrank(client);
        bytes32 streamId = nexus.createStream{value: TOTAL_AMOUNT}(developer, DURATION);
        vm.stopPrank();

        vm.warp(block.timestamp + 7 days);

        vm.prank(developer);
        uint256 claimable = nexus.balanceOf(streamId);
        assertGt(claimable, 0);

        vm.prank(developer);
        nexus.withdraw(streamId);
    }

    function test_PauseAndResume() public {
        vm.startPrank(client);
        bytes32 streamId = nexus.createStream{value: TOTAL_AMOUNT}(developer, DURATION);
        nexus.pauseStream(streamId);
        vm.stopPrank();

        vm.warp(block.timestamp + 10 days);

        vm.prank(developer);
        assertEq(nexus.balanceOf(streamId), 0);

        vm.prank(client);
        nexus.resumeStream(streamId);

        vm.warp(block.timestamp + 5 days);

        vm.prank(developer);
        assertGt(nexus.balanceOf(streamId), 0);
    }
}
