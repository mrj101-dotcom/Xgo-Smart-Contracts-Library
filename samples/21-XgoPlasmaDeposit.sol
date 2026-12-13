// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// Xgo Smart Contracts — 21. Plasma Deposit (root chain)
// Purpose: Record deposits of ETH / ERC20 tokens into a plasma-style
// root-chain contract. Deposits are the entry point: funds locked here
// are later spent on the child chain and withdrawn via an exit.
// Original Xgo code. No OMG Network code copied.
// WARNING: UNAUDITED. Demo / educational use only. Needs an independent
// security audit and testnet testing before any real funds or real users
// touch it. No guarantee. Do not deploy to mainnet as-is.
pragma solidity ^0.8.20;

interface IERC20Minimal {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

contract XgoPlasmaDeposit {
    address public owner;
    address public operator;
    uint256 public nextDepositId;
    uint256 public totalEthDeposited;
    mapping(address => uint256) public totalTokenDeposited; // token => amount
    mapping(uint256 => Deposit) public deposits;

    struct Deposit {
        address depositor;
        address token; // address(0) = ETH
        uint256 amount;
        uint256 blockNumber;
        uint256 timestamp;
        bool exitStarted;
    }

    event DepositMade(uint256 indexed depositId, address indexed depositor, address indexed token, uint256 amount, uint256 blockNumber);
    event OperatorChanged(address indexed oldOperator, address indexed newOperator);
    event DepositMarkedExited(uint256 indexed depositId);

    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    modifier onlyOperator() { require(msg.sender == operator || msg.sender == owner, "Not operator"); _; }

    constructor(address _operator) {
        owner = msg.sender;
        operator = _operator;
        nextDepositId = 1;
    }

    function setOperator(address _operator) external onlyOwner {
        require(_operator != address(0), "Zero address");
        address oldOperator = operator;
        operator = _operator;
        emit OperatorChanged(oldOperator, _operator);
    }

    // Deposit ETH. The deposit id is the receipt the child chain / exit uses.
    function depositEth() external payable returns (uint256 depositId) {
        require(msg.value > 0, "Zero amount");
        depositId = nextDepositId;
        nextDepositId++;
        deposits[depositId] = Deposit({
            depositor: msg.sender,
            token: address(0),
            amount: msg.value,
            blockNumber: block.number,
            timestamp: block.timestamp,
            exitStarted: false
        });
        totalEthDeposited += msg.value;
        emit DepositMade(depositId, msg.sender, address(0), msg.value, block.number);
    }

    // Deposit an ERC20 token. Caller must approve this contract first.
    function depositToken(address token, uint256 amount) external returns (uint256 depositId) {
        require(token != address(0), "Use depositEth for ETH");
        require(amount > 0, "Zero amount");
        bool ok = IERC20Minimal(token).transferFrom(msg.sender, address(this), amount);
        require(ok, "Token transfer failed");
        depositId = nextDepositId;
        nextDepositId++;
        deposits[depositId] = Deposit({
            depositor: msg.sender,
            token: token,
            amount: amount,
            blockNumber: block.number,
            timestamp: block.timestamp,
            exitStarted: false
        });
        totalTokenDeposited[token] += amount;
        emit DepositMade(depositId, msg.sender, token, amount, block.number);
    }

    // Called by the exit contract / operator when an exit starts for a deposit.
    function markExitStarted(uint256 depositId) external onlyOperator {
        require(deposits[depositId].depositor != address(0), "Unknown deposit");
        require(!deposits[depositId].exitStarted, "Exit already started");
        deposits[depositId].exitStarted = true;
        emit DepositMarkedExited(depositId);
    }

    function getDeposit(uint256 depositId) external view returns (Deposit memory) {
        require(deposits[depositId].depositor != address(0), "Unknown deposit");
        return deposits[depositId];
    }
}
