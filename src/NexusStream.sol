// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title NexusStream
 * @notice A milestone-locked freelance escrow and token streaming protocol.
 * @dev Highly optimized for gas using lazy-evaluation time delta math.
 */
contract NexusStream {

    // ==========================================
    // CUSTOM ERRORS (Gas Optimized)
    // ==========================================
    error NexusStream__ZeroAddress();
    error NexusStream__InvalidAmount();
    error NexusStream__InvalidDuration();
    error NexusStream__StreamDoesNotExist();
    error NexusStream__StreamIsPaused();
    error NexusStream__StreamNotPaused();
    error NexusStream__Unauthorized();
    error NexusStream__InsufficientFunds();
    error NexusStream__MilestoneNotApproved();

    // ==========================================
    // DATA STRUCTURES (Structs)
    // ==========================================
    struct Stream {
        address client;
        address developer;
        uint256 totalAmount;
        uint256 ratePerSecond;
        uint256 startTime;
        uint256 stopTime;
        uint256 remainingFunds;
        uint256 lastWithdrawn;
        uint256 pausedAt;
        bool isPaused;
    }

    struct Milestone {
        string description;
        uint256 allocation;
        bool isApproved;
    }

    // ==========================================
    // STATE VARIABLES
    // ==========================================
    mapping(bytes32 => Stream) public streams;
    mapping(bytes32 => Milestone[]) public streamMilestones;
    uint256 public streamCount;

    // ==========================================
    // EVENTS
    // ==========================================
    event StreamCreated(
        bytes32 indexed streamId, 
        address indexed client, 
        address indexed developer, 
        uint256 amount, 
        uint256 startTime, 
        uint256 stopTime
    );
    event WithdrawalOccurred(bytes32 indexed streamId, address indexed developer, uint256 amount);
    event StreamPaused(bytes32 indexed streamId, uint256 pausedAt);
    event StreamResumed(bytes32 indexed streamId, uint256 resumedAt);
    event MilestoneApproved(bytes32 indexed streamId, uint256 index);

    // ==========================================
    // CREATE STREAM
    // ==========================================
    function createStream(address _developer, uint256 _duration) external payable returns (bytes32 streamId) {
        if (_developer == address(0)) revert NexusStream__ZeroAddress();
        if (msg.value == 0) revert NexusStream__InvalidAmount();
        if (_duration == 0) revert NexusStream__InvalidDuration();

        streamCount++;

        streamId = keccak256(abi.encodePacked(msg.sender, _developer, streamCount, block.timestamp));

        uint256 ratePerSecond = msg.value / _duration;
        if (ratePerSecond == 0) revert NexusStream__InvalidAmount();

        streams[streamId] = Stream({
            client: msg.sender,
            developer: _developer,
            totalAmount: msg.value,
            ratePerSecond: ratePerSecond,
            startTime: block.timestamp,
            stopTime: block.timestamp + _duration,
            remainingFunds: msg.value,
            lastWithdrawn: block.timestamp,
            pausedAt: 0,
            isPaused: false
        });

        emit StreamCreated(streamId, msg.sender, _developer, msg.value, block.timestamp, block.timestamp + _duration);
    }

    // ==========================================
    // BALANCE & WITHDRAW
    // ==========================================
    function balanceOf(bytes32 _streamId) public view returns (uint256 claimable) {
        Stream memory stream = streams[_streamId];
        if (stream.client == address(0)) revert NexusStream__StreamDoesNotExist();

        if (block.timestamp <= stream.startTime) {
            return 0;
        }

        uint256 referenceTime = block.timestamp > stream.stopTime ? stream.stopTime : block.timestamp;

        if (stream.isPaused) {
            referenceTime = stream.pausedAt;
        }

        uint256 timeElapsed = referenceTime - stream.lastWithdrawn;
        claimable = timeElapsed * stream.ratePerSecond;

        if (claimable > stream.remainingFunds) {
            claimable = stream.remainingFunds;
        }
    }

    function withdraw(bytes32 _streamId) external {
        Stream storage stream = streams[_streamId];
        if (msg.sender != stream.developer) revert NexusStream__Unauthorized();
        if (stream.isPaused) revert NexusStream__StreamIsPaused();

        uint256 amountToWithdraw = balanceOf(_streamId);
        if (amountToWithdraw == 0) revert NexusStream__InsufficientFunds();

        stream.lastWithdrawn = block.timestamp;
        stream.remainingFunds -= amountToWithdraw;

        (bool success, ) = payable(stream.developer).call{value: amountToWithdraw}("");
        if (!success) revert NexusStream__InsufficientFunds();

        emit WithdrawalOccurred(_streamId, stream.developer, amountToWithdraw);
    }

    // ==========================================
    // MILESTONES + PAUSE / RESUME
    // ==========================================
    function addMilestones(
        bytes32 _streamId,
        string[] calldata _descriptions,
        uint256[] calldata _allocations
    ) external {
        Stream storage stream = streams[_streamId];
        if (stream.client == address(0)) revert NexusStream__StreamDoesNotExist();
        if (msg.sender != stream.client) revert NexusStream__Unauthorized();
        if (_descriptions.length != _allocations.length || _descriptions.length == 0) 
            revert NexusStream__InvalidAmount();

        uint256 totalAlloc = 0;
        for (uint256 i = 0; i < _allocations.length; i++) {
            if (_allocations[i] == 0) revert NexusStream__InvalidAmount();
            totalAlloc += _allocations[i];
            streamMilestones[_streamId].push(Milestone({
                description: _descriptions[i],
                allocation: _allocations[i],
                isApproved: false
            }));
        }
        if (totalAlloc > stream.totalAmount) revert NexusStream__InvalidAmount();
    }

    function approveMilestone(bytes32 _streamId, uint256 _milestoneIndex) external {
        Stream storage stream = streams[_streamId];
        if (stream.client == address(0)) revert NexusStream__StreamDoesNotExist();
        if (msg.sender != stream.client) revert NexusStream__Unauthorized();

        Milestone[] storage milestones = streamMilestones[_streamId];
        if (_milestoneIndex >= milestones.length) revert NexusStream__MilestoneNotApproved();

        milestones[_milestoneIndex].isApproved = true;
        emit MilestoneApproved(_streamId, _milestoneIndex);
    }

    function pauseStream(bytes32 _streamId) external {
        Stream storage stream = streams[_streamId];
        if (stream.client == address(0)) revert NexusStream__StreamDoesNotExist();
        if (msg.sender != stream.client) revert NexusStream__Unauthorized();
        if (stream.isPaused) revert NexusStream__StreamIsPaused();

        stream.isPaused = true;
        stream.pausedAt = block.timestamp;
        emit StreamPaused(_streamId, block.timestamp);
    }

    function resumeStream(bytes32 _streamId) external {
        Stream storage stream = streams[_streamId];
        if (stream.client == address(0)) revert NexusStream__StreamDoesNotExist();
        if (msg.sender != stream.client) revert NexusStream__Unauthorized();
        if (!stream.isPaused) revert NexusStream__StreamNotPaused();

        stream.isPaused = false;
        stream.pausedAt = 0;
        emit StreamResumed(_streamId, block.timestamp);
    }

    function getStream(bytes32 _streamId) external view returns (
        Stream memory stream,
        Milestone[] memory milestones
    ) {
        if (streams[_streamId].client == address(0)) revert NexusStream__StreamDoesNotExist();
        return (streams[_streamId], streamMilestones[_streamId]);
    }
}
