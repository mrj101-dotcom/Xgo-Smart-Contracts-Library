// Copyright © 2026 Joel Garland / Xgo — All Rights Reserved.
// Do not copy, redistribute or use commercially without permission.
// SPDX-License-Identifier: MIT
// Garland Smart Contracts — 2. NFT Collection (ERC721)
// Purpose: A capped NFT collection with public mint, per-wallet limit, and
// owner withdrawal of mint proceeds.
// Who buys it: Artists, creators, game projects, and brands launching NFTs.
// Price guide: AUD $500–800 / USD $350–550
// WARNING: UNAUDITED. Demo / educational use only. Needs an independent
// security audit before any real funds or real users touch it. No guarantee.
pragma solidity ^0.8.20;

contract GarlandNFT {
    string public name = "Garland Collection";
    string public symbol = "GRLD-NFT";
    uint256 public maxSupply = 10000;
    uint256 public mintPrice = 0.05 ether;
    uint256 public maxPerWallet = 5;
    uint256 public totalSupply;
    address public owner;
    string public baseURI;

    mapping(uint256 => address) public ownerOf;
    mapping(address => uint256) public balanceOf;
    mapping(address => uint256) public mintedBy;

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Mint(address indexed to, uint256 indexed tokenId);

    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }

    constructor(string memory _baseURI) {
        owner = msg.sender;
        baseURI = _baseURI;
    }

    function mint(uint256 quantity) external payable {
        require(totalSupply + quantity <= maxSupply, "Exceeds max supply");
        require(mintedBy[msg.sender] + quantity <= maxPerWallet, "Exceeds wallet limit");
        require(msg.value >= mintPrice * quantity, "Insufficient payment");
        for (uint256 i = 0; i < quantity; i++) {
            uint256 tokenId = totalSupply + 1;
            totalSupply = tokenId;
            ownerOf[tokenId] = msg.sender;
            balanceOf[msg.sender] += 1;
            mintedBy[msg.sender] += 1;
            emit Mint(msg.sender, tokenId);
            emit Transfer(address(0), msg.sender, tokenId);
        }
    }

    function transferFrom(address from, address to, uint256 tokenId) external {
        require(ownerOf[tokenId] == from, "Not token owner");
        require(msg.sender == from, "Only owner can transfer");
        require(to != address(0), "Zero address");
        ownerOf[tokenId] = to;
        balanceOf[from] -= 1;
        balanceOf[to] += 1;
        emit Transfer(from, to, tokenId);
    }

    function tokenURI(uint256 tokenId) external view returns (string memory) {
        require(ownerOf[tokenId] != address(0), "Token does not exist");
        return string(abi.encodePacked(baseURI, _toString(tokenId), ".json"));
    }

    function setBaseURI(string memory _baseURI) external onlyOwner { baseURI = _baseURI; }
    function setMintPrice(uint256 _price) external onlyOwner { mintPrice = _price; }

    function withdraw() external onlyOwner {
        (bool ok, ) = payable(owner).call{value: address(this).balance}("");
        require(ok, "Withdraw failed");
    }

    function _toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value; uint256 digits;
        while (temp != 0) { digits++; temp /= 10; }
        bytes memory buffer = new bytes(digits);
        while (value != 0) { digits -= 1; buffer[digits] = bytes1(uint8(48 + uint256(value % 10))); value /= 10; }
        return string(buffer);
    }
}
