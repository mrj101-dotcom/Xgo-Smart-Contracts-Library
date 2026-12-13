// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// Xgo Smart Contracts — 24. Plasma Child Chain
// Purpose: A simple child-chain state record. The operator submits blocks
// (block number + block hash) in order; anyone can read the latest block
// and check a block hash. A block can be flagged for dispute, which the
// operator can then resolve. This is a state record only — it does not
// verify transactions or Merkle proofs; a production child chain needs
// full transaction validation and fraud proofs.
// Original Xgo code. No OMG Network code copied.
// WARNING: UNAUDITED. Demo / educational use only. Needs an independent
// security audit and testnet testing before any real funds or real users
// touch it. No guarantee. Do not deploy to mainnet as-is.
pragma solidity ^0.8.20;

contract XgoPlasmaChildChain {
    address public owner;
    address public operator;
    uint256 public latestBlockNumber;
    uint256 public totalBlocksSubmitted;

    struct ChildBlock {
        uint256 blockNumber;
        bytes32 blockHash;
        address submitter;
        uint256 timestamp;
        bool disputed;
        bool resolved;
    }

    mapping(uint256 => ChildBlock) public blocks;

    event BlockSubmitted(uint256 indexed blockNumber, bytes32 indexed blockHash, address indexed submitter, uint256 timestamp);
    event BlockDisputed(uint256 indexed blockNumber, address indexed disputer, string reason);
    event BlockDisputeResolved(uint256 indexed blockNumber, bool upheld);
    event OperatorChanged(address indexed oldOperator, address indexed newOperator);

    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    modifier onlyOperator() { require(msg.sender == operator || msg.sender == owner, "Not operator"); _; }

    constructor(address _operator) {
        owner = msg.sender;
        operator = _operator;
    }

    function setOperator(address _operator) external onlyOwner {
        require(_operator != address(0), "Zero address");
        address oldOperator = operator;
        operator = _operator;
        emit OperatorChanged(oldOperator, _operator);
    }

    // Submit the next child-chain block, in order, with its hash.
    function submitBlock(bytes32 blockHash) external onlyOperator returns (uint256 blockNumber) {
        require(blockHash != bytes32(0), "Empty block hash");
        blockNumber = latestBlockNumber + 1;
        blocks[blockNumber] = ChildBlock({
            blockNumber: blockNumber,
            blockHash: blockHash,
            submitter: msg.sender,
            timestamp: block.timestamp,
            disputed: false,
            resolved: false
        });
        latestBlockNumber = blockNumber;
        totalBlocksSubmitted++;
        emit BlockSubmitted(blockNumber, blockHash, msg.sender, block.timestamp);
    }

    // Anyone can flag a block for dispute (e.g. it contains an invalid transaction).
    function disputeBlock(uint256 blockNumber, string calldata reason) external {
        require(blockNumber > 0 && blockNumber <= latestBlockNumber, "Unknown block");
        require(!blocks[blockNumber].disputed, "Already disputed");
        blocks[blockNumber].disputed = true;
        emit BlockDisputed(blockNumber, msg.sender, reason);
    }

    // Operator resolves a dispute. upheld = the block was bad.
    function resolveDispute(uint256 blockNumber, bool upheld) external onlyOperator {
        require(blocks[blockNumber].disputed, "Not disputed");
        require(!blocks[blockNumber].resolved, "Already resolved");
        blocks[blockNumber].resolved = true;
        emit BlockDisputeResolved(blockNumber, upheld);
    }

    function getBlock(uint256 blockNumber) external view returns (ChildBlock memory) {
        require(blockNumber > 0 && blockNumber <= latestBlockNumber, "Unknown block");
        return blocks[blockNumber];
    }

    function latestBlockHash() external view returns (bytes32) {
        if (latestBlockNumber == 0) return bytes32(0);
        return blocks[latestBlockNumber].blockHash;
    }
}
