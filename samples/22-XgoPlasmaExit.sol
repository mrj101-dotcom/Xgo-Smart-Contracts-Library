// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// Xgo Smart Contracts — 22. Plasma Exit (withdrawal)
// Purpose: Request a withdrawal (exit) from the plasma child chain back
// to the root chain. An exit posts a bond, waits out a challenge period
// (default 7 days) so anyone can challenge a fraudulent exit, and can
// only be finalised after the period if it was not challenged.
// The vault releases the funds only on a finalised exit.
// Original Xgo code. No OMG Network code copied.
// WARNING: UNAUDITED. Demo / educational use only. Needs an independent
// security audit and testnet testing before any real funds or real users
// touch it. No guarantee. Do not deploy to mainnet as-is.
pragma solidity ^0.8.20;

interface IPlasmaVaultMinimal {
    function releaseExit(uint256 exitId) external;
}

contract XgoPlasmaExit {
    address public owner;
    address public challengeContract; // XgoPlasmaChallenge, set by owner
    address public vault; // XgoPlasmaVault, set by owner (optional; when set, finalise also releases funds)
    uint256 public challengePeriod = 7 days;
    uint256 public exitBond = 0.01 ether;
    uint256 public nextExitId;

    enum ExitStatus { Pending, Finalised, Challenged, Cancelled }

    struct ExitRequest {
        address requester;
        address token; // address(0) = ETH
        uint256 amount;
        uint256 depositId;
        uint256 bond;
        uint256 requestedAt;
        ExitStatus status;
    }

    mapping(uint256 => ExitRequest) public exits;

    event ExitRequested(uint256 indexed exitId, address indexed requester, address indexed token, uint256 amount, uint256 depositId, uint256 requestedAt);
    event ExitFinalised(uint256 indexed exitId, address indexed requester, uint256 amount);
    event ExitChallenged(uint256 indexed exitId, address indexed challenger);
    event ExitCancelled(uint256 indexed exitId, string reason);
    event ChallengeContractSet(address indexed challengeContract);
    event VaultSet(address indexed vault);
    event ChallengePeriodSet(uint256 challengePeriod);
    event ExitBondSet(uint256 exitBond);

    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    modifier onlyChallengeContract() { require(msg.sender == challengeContract, "Not challenge contract"); _; }

    constructor() {
        owner = msg.sender;
        nextExitId = 1;
    }

    function setChallengeContract(address _challengeContract) external onlyOwner {
        require(_challengeContract != address(0), "Zero address");
        challengeContract = _challengeContract;
        emit ChallengeContractSet(_challengeContract);
    }

    /// @notice Set the vault that releases funds on a finalised exit.
    /// When set, finaliseExit() calls vault.releaseExit(exitId) atomically:
    /// if the vault cannot pay, finalisation reverts and nothing is lost.
    function setVault(address _vault) external onlyOwner {
        vault = _vault;
        emit VaultSet(_vault);
    }

    function setChallengePeriod(uint256 _period) external onlyOwner {
        require(_period > 0, "Zero period");
        challengePeriod = _period;
        emit ChallengePeriodSet(_period);
    }

    function setExitBond(uint256 _bond) external onlyOwner {
        exitBond = _bond;
        emit ExitBondSet(_bond);
    }

    // Start an exit. The bond is held until finalisation (refunded) or
    // a successful challenge (paid to the challenger).
    function requestExit(address token, uint256 amount, uint256 depositId) external payable returns (uint256 exitId) {
        require(amount > 0, "Zero amount");
        require(msg.value >= exitBond, "Bond too low");
        exitId = nextExitId;
        nextExitId++;
        exits[exitId] = ExitRequest({
            requester: msg.sender,
            token: token,
            amount: amount,
            depositId: depositId,
            bond: msg.value,
            requestedAt: block.timestamp,
            status: ExitStatus.Pending
        });
        emit ExitRequested(exitId, msg.sender, token, amount, depositId, block.timestamp);
    }

    function challengePeriodEnds(uint256 exitId) public view returns (uint256) {
        return exits[exitId].requestedAt + challengePeriod;
    }

    function canFinalise(uint256 exitId) public view returns (bool) {
        ExitRequest storage e = exits[exitId];
        return e.status == ExitStatus.Pending && block.timestamp >= challengePeriodEnds(exitId);
    }

    // Called by the challenge contract when an exit is successfully challenged.
    function markChallenged(uint256 exitId) external onlyChallengeContract {
        require(exits[exitId].status == ExitStatus.Pending, "Not pending");
        exits[exitId].status = ExitStatus.Challenged;
        emit ExitChallenged(exitId, msg.sender);
    }

    // Called by the challenge contract when a challenge fails / is resolved
    // in favour of the exit, so the exit can proceed again.
    function clearChallenge(uint256 exitId) external onlyChallengeContract {
        require(exits[exitId].status == ExitStatus.Challenged, "Not challenged");
        exits[exitId].status = ExitStatus.Pending;
    }

    // Called by the challenge contract when a challenge is upheld: the exit
    // was fraudulent, so it is cancelled and the exit bond goes to the
    // challenger as their reward. Without this the bond would be stuck.
    function cancelExitByChallenge(uint256 exitId, address challenger) external onlyChallengeContract {
        ExitRequest storage e = exits[exitId];
        require(e.status == ExitStatus.Challenged, "Not challenged");
        require(challenger != address(0), "Zero challenger");
        e.status = ExitStatus.Cancelled;
        uint256 bond = e.bond;
        e.bond = 0;
        if (bond > 0) {
            (bool ok, ) = payable(challenger).call{value: bond}("");
            require(ok, "Bond payout failed");
        }
        emit ExitCancelled(exitId, "Cancelled by valid challenge");
    }

    // Finalise after the challenge period. Refunds the bond to the requester.
    // If a vault is set, the vault releases the exit funds atomically first.
    function finaliseExit(uint256 exitId) external {
        ExitRequest storage e = exits[exitId];
        require(e.status == ExitStatus.Pending, "Not pending");
        require(block.timestamp >= challengePeriodEnds(exitId), "Challenge period not over");
        require(msg.sender == e.requester || msg.sender == owner, "Not requester or owner");
        e.status = ExitStatus.Finalised;
        if (vault != address(0)) {
            IPlasmaVaultMinimal(vault).releaseExit(exitId);
        }
        uint256 bond = e.bond;
        e.bond = 0;
        if (bond > 0) {
            (bool ok, ) = payable(e.requester).call{value: bond}("");
            require(ok, "Bond refund failed");
        }
        emit ExitFinalised(exitId, e.requester, e.amount);
    }

    // Requester can cancel a pending exit and get the bond back.
    function cancelExit(uint256 exitId) external {
        ExitRequest storage e = exits[exitId];
        require(msg.sender == e.requester, "Not requester");
        require(e.status == ExitStatus.Pending, "Not pending");
        e.status = ExitStatus.Cancelled;
        uint256 bond = e.bond;
        e.bond = 0;
        if (bond > 0) {
            (bool ok, ) = payable(e.requester).call{value: bond}("");
            require(ok, "Bond refund failed");
        }
        emit ExitCancelled(exitId, "Cancelled by requester");
    }

    function getExit(uint256 exitId) external view returns (ExitRequest memory) {
        require(exits[exitId].requester != address(0), "Unknown exit");
        return exits[exitId];
    }
}
