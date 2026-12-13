// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// Xgo Smart Contracts — 25. Plasma Vault
// Purpose: Hold deposited funds (ETH / ERC20) for a plasma system and
// release them only on a valid, finalised exit. Only the authorised exit
// contract (XgoPlasmaExit) can trigger a release, and only the owner can
// change that address or pause releases. Deposits arrive here from the
// deposit contract; the vault never releases funds on its own say-so.
// Original Xgo code. No OMG Network code copied.
// WARNING: UNAUDITED. Demo / educational use only. Needs an independent
// security audit and testnet testing before any real funds or real users
// touch it. No guarantee. Do not deploy to mainnet as-is.
pragma solidity ^0.8.20;

interface IERC20Minimal {
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

interface IPlasmaExitForVault {
    function getExit(uint256 exitId) external view returns (
        address requester, address token, uint256 amount, uint256 depositId,
        uint256 bond, uint256 requestedAt, uint8 status
    );
}

contract XgoPlasmaVault {
    address public owner;
    address public exitContract; // XgoPlasmaExit — only this contract can release
    address public depositContract; // XgoPlasmaDeposit — informational / funding source
    address public massExitContract; // XgoPlasmaMassExit — only this contract can release mass-exit claims
    bool public paused;
    mapping(address => uint256) public released; // token => total released
    mapping(uint256 => bool) public exitReleased; // exitId => already paid out
    mapping(uint256 => mapping(address => bool)) public massExitReleased; // roundId => user => paid out

    event FundsReceived(address indexed from, address indexed token, uint256 amount);
    event FundsReleased(uint256 indexed exitId, address indexed to, address indexed token, uint256 amount);
    event MassExitReleased(uint256 indexed roundId, address indexed to, uint256 amount);
    event ExitContractSet(address indexed exitContract);
    event DepositContractSet(address indexed depositContract);
    event MassExitContractSet(address indexed massExitContract);
    event Paused(bool paused);

    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    modifier onlyExitContract() { require(msg.sender == exitContract, "Not exit contract"); _; }
    modifier onlyMassExitContract() { require(msg.sender == massExitContract, "Not mass exit contract"); _; }
    modifier whenNotPaused() { require(!paused, "Paused"); _; }

    constructor(address _exitContract, address _depositContract) {
        owner = msg.sender;
        exitContract = _exitContract;
        depositContract = _depositContract;
    }

    function setExitContract(address _exitContract) external onlyOwner {
        require(_exitContract != address(0), "Zero address");
        exitContract = _exitContract;
        emit ExitContractSet(_exitContract);
    }

    function setDepositContract(address _depositContract) external onlyOwner {
        require(_depositContract != address(0), "Zero address");
        depositContract = _depositContract;
        emit DepositContractSet(_depositContract);
    }

    function setMassExitContract(address _massExitContract) external onlyOwner {
        require(_massExitContract != address(0), "Zero address");
        massExitContract = _massExitContract;
        emit MassExitContractSet(_massExitContract);
    }

    function setPaused(bool _paused) external onlyOwner {
        paused = _paused;
        emit Paused(_paused);
    }

    // Accept ETH (e.g. forwarded from the deposit contract).
    receive() external payable {
        emit FundsReceived(msg.sender, address(0), msg.value);
    }

    // Release funds for a finalised exit. Status 1 = Finalised in XgoPlasmaExit.
    // Callable only by the exit contract, once per exit id, when not paused.
    function releaseExit(uint256 exitId) external onlyExitContract whenNotPaused {
        require(!exitReleased[exitId], "Exit already released");
        (address requester, address token, uint256 amount, , , , uint8 status) =
            IPlasmaExitForVault(exitContract).getExit(exitId);
        require(status == 1, "Exit not finalised");
        require(requester != address(0) && amount > 0, "Bad exit");
        exitReleased[exitId] = true;
        released[token] += amount;
        if (token == address(0)) {
            require(address(this).balance >= amount, "Insufficient ETH");
            (bool ok, ) = payable(requester).call{value: amount}("");
            require(ok, "ETH release failed");
        } else {
            require(IERC20Minimal(token).balanceOf(address(this)) >= amount, "Insufficient tokens");
            bool ok = IERC20Minimal(token).transfer(requester, amount);
            require(ok, "Token release failed");
        }
        emit FundsReleased(exitId, requester, token, amount);
    }

    // Release an ETH mass-exit claim. Only the authorised mass-exit contract
    // can call this, once per (roundId, user), when not paused.
    function releaseMassExit(uint256 roundId, address user, uint256 amount) external onlyMassExitContract whenNotPaused {
        require(user != address(0) && amount > 0, "Bad claim");
        require(!massExitReleased[roundId][user], "Claim already released");
        require(address(this).balance >= amount, "Insufficient ETH");
        massExitReleased[roundId][user] = true;
        released[address(0)] += amount;
        (bool ok, ) = payable(user).call{value: amount}("");
        require(ok, "ETH release failed");
        emit MassExitReleased(roundId, user, amount);
    }

    // Owner can recover funds only to the deposit contract address, never
    // to an arbitrary address — a safety limit for this educational vault.
    function recoverToDepositContract(address token, uint256 amount) external onlyOwner {
        require(depositContract != address(0), "No deposit contract");
        if (token == address(0)) {
            (bool ok, ) = payable(depositContract).call{value: amount}("");
            require(ok, "ETH recovery failed");
        } else {
            bool ok = IERC20Minimal(token).transfer(depositContract, amount);
            require(ok, "Token recovery failed");
        }
        emit FundsReleased(0, depositContract, token, amount);
    }

    function ethBalance() external view returns (uint256) {
        return address(this).balance;
    }

    function tokenBalance(address token) external view returns (uint256) {
        return IERC20Minimal(token).balanceOf(address(this));
    }
}
