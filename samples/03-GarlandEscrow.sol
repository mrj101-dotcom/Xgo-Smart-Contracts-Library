// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// Garland Smart Contracts — 3. Freelance / Marketplace Escrow
// Purpose: Buyer locks ETH in escrow. Seller delivers work. Buyer (or an
// arbiter if disputed) releases funds to the seller, or refunds the buyer.
// Who buys it: Freelance platforms, marketplaces, and anyone selling a
// service or item who wants trustless payment protection.
// Price guide: AUD $700–1,200 / USD $500–800
// WARNING: UNAUDITED. Demo / educational use only. Needs an independent
// security audit before any real funds or real users touch it. No guarantee.
pragma solidity ^0.8.20;

contract GarlandEscrow {
    address public owner;
    address public arbiter;

    enum State { Created, Funded, Delivered, Released, Refunded, Disputed }
    struct Deal {
        address buyer;
        address seller;
        uint256 amount;
        State state;
        string description;
    }

    Deal[] public deals;
    event DealCreated(uint256 indexed dealId, address buyer, address seller, uint256 amount);
    event Funded(uint256 indexed dealId);
    event Delivered(uint256 indexed dealId);
    event Released(uint256 indexed dealId);
    event Refunded(uint256 indexed dealId);
    event Disputed(uint256 indexed dealId);

    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }

    constructor(address _arbiter) {
        owner = msg.sender;
        arbiter = _arbiter;
    }

    function setArbiter(address _arbiter) external onlyOwner { arbiter = _arbiter; }

    function createDeal(address seller, string memory description) external returns (uint256) {
        require(seller != address(0) && seller != msg.sender, "Bad seller");
        deals.push(Deal(msg.sender, seller, 0, State.Created, description));
        uint256 id = deals.length - 1;
        emit DealCreated(id, msg.sender, seller, 0);
        return id;
    }

    function fundDeal(uint256 dealId) external payable {
        Deal storage d = deals[dealId];
        require(msg.sender == d.buyer, "Only buyer funds");
        require(d.state == State.Created, "Wrong state");
        require(msg.value > 0, "No funds");
        d.amount = msg.value;
        d.state = State.Funded;
        emit Funded(dealId);
    }

    function markDelivered(uint256 dealId) external {
        Deal storage d = deals[dealId];
        require(msg.sender == d.seller, "Only seller");
        require(d.state == State.Funded, "Wrong state");
        d.state = State.Delivered;
        emit Delivered(dealId);
    }

    // Buyer confirms delivery and releases funds to the seller.
    function release(uint256 dealId) external {
        Deal storage d = deals[dealId];
        require(msg.sender == d.buyer, "Only buyer releases");
        require(d.state == State.Delivered || d.state == State.Funded, "Wrong state");
        d.state = State.Released;
        (bool ok, ) = payable(d.seller).call{value: d.amount}("");
        require(ok, "Release failed");
        emit Released(dealId);
    }

    // Buyer raises a dispute; arbiter decides.
    function raiseDispute(uint256 dealId) external {
        Deal storage d = deals[dealId];
        require(msg.sender == d.buyer || msg.sender == d.seller, "Party only");
        require(d.state == State.Funded || d.state == State.Delivered, "Wrong state");
        d.state = State.Disputed;
        emit Disputed(dealId);
    }

    function resolveDispute(uint256 dealId, bool paySeller) external {
        Deal storage d = deals[dealId];
        require(msg.sender == arbiter, "Only arbiter");
        require(d.state == State.Disputed, "Not disputed");
        address payee = paySeller ? d.seller : d.buyer;
        d.state = paySeller ? State.Released : State.Refunded;
        (bool ok, ) = payable(payee).call{value: d.amount}("");
        require(ok, "Payout failed");
        if (paySeller) emit Released(dealId); else emit Refunded(dealId);
    }

    function dealCount() external view returns (uint256) { return deals.length; }
}
