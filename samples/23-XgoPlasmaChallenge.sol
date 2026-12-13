// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// Xgo Smart Contracts — 23. Plasma Challenge
// Purpose: Challenge a fraudulent plasma exit. A challenger posts a bond
// and a proof hash (e.g. proof the funds were already spent on the child
// chain). The operator resolves the challenge: if the challenge is valid
// the exit is cancelled and the challenger is rewarded from the exit bond;
// if it is invalid the challenger's bond is slashed to the exit requester.
// Original Xgo code. No OMG Network code copied.
// WARNING: UNAUDITED. Demo / educational use only. Needs an independent
// security audit and testnet testing before any real funds or real users
// touch it. No guarantee. Do not deploy to mainnet as-is.
pragma solidity ^0.8.20;

interface IPlasmaExitMinimal {
    function markChallenged(uint256 exitId) external;
    function clearChallenge(uint256 exitId) external;
    function cancelExitByChallenge(uint256 exitId, address challenger) external;
    function getExit(uint256 exitId) external view returns (
        address requester, address token, uint256 amount, uint256 depositId,
        uint256 bond, uint256 requestedAt, uint8 status
    );
}

contract XgoPlasmaChallenge {
    address public owner;
    address public operator;
    address public exitContract; // XgoPlasmaExit
    uint256 public challengeBond = 0.01 ether;
    uint256 public nextChallengeId;

    enum ChallengeStatus { Open, Valid, Invalid }

    struct Challenge {
        uint256 exitId;
        address challenger;
        bytes32 proofHash; // hash of the proof the exit is fraudulent
        string proofNote;
        uint256 bond;
        uint256 createdAt;
        ChallengeStatus status;
    }

    mapping(uint256 => Challenge) public challenges;
    mapping(uint256 => uint256) public challengeByExit; // exitId => challengeId

    event ChallengeOpened(uint256 indexed challengeId, uint256 indexed exitId, address indexed challenger, bytes32 proofHash);
    event ChallengeResolved(uint256 indexed challengeId, uint256 indexed exitId, bool valid, address indexed resolver);
    event OperatorChanged(address indexed oldOperator, address indexed newOperator);
    event ExitContractSet(address indexed exitContract);

    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    modifier onlyOperator() { require(msg.sender == operator || msg.sender == owner, "Not operator"); _; }

    constructor(address _exitContract, address _operator) {
        owner = msg.sender;
        exitContract = _exitContract;
        operator = _operator;
        nextChallengeId = 1;
    }

    function setOperator(address _operator) external onlyOwner {
        require(_operator != address(0), "Zero address");
        address oldOperator = operator;
        operator = _operator;
        emit OperatorChanged(oldOperator, _operator);
    }

    function setExitContract(address _exitContract) external onlyOwner {
        require(_exitContract != address(0), "Zero address");
        exitContract = _exitContract;
        emit ExitContractSet(_exitContract);
    }

    // Open a challenge against a pending exit. Posts a bond.
    function challengeExit(uint256 exitId, bytes32 proofHash, string calldata proofNote) external payable returns (uint256 challengeId) {
        require(msg.value >= challengeBond, "Bond too low");
        require(challengeByExit[exitId] == 0, "Exit already challenged");
        challengeId = nextChallengeId;
        nextChallengeId++;
        challenges[challengeId] = Challenge({
            exitId: exitId,
            challenger: msg.sender,
            proofHash: proofHash,
            proofNote: proofNote,
            bond: msg.value,
            createdAt: block.timestamp,
            status: ChallengeStatus.Open
        });
        challengeByExit[exitId] = challengeId;
        IPlasmaExitMinimal(exitContract).markChallenged(exitId);
        emit ChallengeOpened(challengeId, exitId, msg.sender, proofHash);
    }

    // Operator resolves the challenge after checking the proof off-chain / on-chain.
    // valid = exit was fraudulent: exit stays cancelled, challenger is rewarded.
    // invalid = exit was honest: exit can proceed, challenger bond is slashed.
    function resolveChallenge(uint256 challengeId, bool valid) external onlyOperator {
        Challenge storage c = challenges[challengeId];
        require(c.status == ChallengeStatus.Open, "Not open");
        c.status = valid ? ChallengeStatus.Valid : ChallengeStatus.Invalid;
        uint256 bond = c.bond;
        c.bond = 0;
        if (valid) {
            // Fraud confirmed: cancel the exit and pay its bond to the challenger.
            IPlasmaExitMinimal(exitContract).cancelExitByChallenge(c.exitId, c.challenger);
        } else {
            IPlasmaExitMinimal(exitContract).clearChallenge(c.exitId);
            // Exit is honest again: allow it to be challenged again later.
            delete challengeByExit[c.exitId];
        }
        if (bond > 0) {
            // Valid challenge: challenger keeps their bond (reward is the
            // exit bond, paid by cancelExitByChallenge above).
            // Invalid challenge: bond is slashed to the exit requester.
            address payee = valid ? c.challenger : _exitRequester(c.exitId);
            (bool ok, ) = payable(payee).call{value: bond}("");
            require(ok, "Bond payout failed");
        }
        emit ChallengeResolved(challengeId, c.exitId, valid, msg.sender);
    }

    function _exitRequester(uint256 exitId) internal view returns (address) {
        (address requester, , , , , , ) = IPlasmaExitMinimal(exitContract).getExit(exitId);
        return requester;
    }

    function getChallenge(uint256 challengeId) external view returns (Challenge memory) {
        require(challenges[challengeId].challenger != address(0), "Unknown challenge");
        return challenges[challengeId];
    }
}
