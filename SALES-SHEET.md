# Garland Smart Contracts — Sales Sheet

**Ready-made Solidity smart contracts, built to sell. One library, 800 contracts.**

## What you get

| # | Contract | What it does |
|---|----------|--------------|
| 1 | GarlandToken | ERC20 token — mint, burn, transfer |
| 2 | GarlandNFT | NFT collection — capped mint, per-wallet limit |
| 3 | GarlandEscrow | Freelance escrow — fund, deliver, release, dispute |
| 4 | GarlandStaking | Stake tokens, earn rewards over time |
| 5 | GarlandMarketplace | List & buy assets, platform fee |
| 6 | GarlandVesting | Token lock — cliff + linear release |
| 7 | GarlandMultiSig | Shared wallet — 2-of-3 confirm to spend |
| 8 | GarlandCrowdsale | Presale — buy with ETH, cap, refund if goal missed |
| 9 | GarlandPaymentSplitter | Split ETH & tokens between payees |
| 10 | GarlandDAO | Proposals, token voting, execute |
| 11 | GarlandLottery | Buy a ticket, draw a winner, pot pays out |
| 12 | GarlandGovernanceToken | ERC20 with voting power & delegation |
| 13 | GarlandStablecoin | Dollar-pegged stablecoin, ETH collateral, redeemable |
| 14 | GarlandFlashLoan | Borrow, use, repay + fee in one transaction |
| 15 | GarlandYieldFarm | Deposit, earn yield per block, harvest |
| 16 | GarlandInsurance | Cover pool — premium, member-voted claims |
| 17 | GarlandAuction | English auction — highest bidder wins |
| 18 | GarlandRoyaltyNFT | NFT with on-chain royalties (5%) |
| 19 | GarlandBridge | Lock-and-mint token bridge (demo) |
| 20 | GarlandIdentity | On-chain identity / KYC attestation registry |

All in Solidity 0.8.x, self-contained, no dependencies to install.
The 20 core contracts compile clean with solc 0.8.24. A 34-file sample of the 500 library contracts was compile-checked 34/34 clean, all 30 originals 30/30 clean, and a 25-file sample of the 250 new-avenue contracts 25/25 clean (10 Dec 2026). The remaining new files were generated from the same proven templates and were NOT individually compile-checked; check any file before selling it.

## Prices

- **Single contract:** AUD $300–2,000 (depends on complexity)
- **Any 3 contracts:** AUD $1,500
- **Suite (first 10 contracts):** **AUD $4,999 / USD $3,300** — one-off
- **Full suite (all 20 core contracts):** **AUD $7,999 / USD $5,300** — one-off
- **FULL LIBRARY (all 800 contracts):** **AUD $24,999 / USD $16,500** — one-off
- Rebrand to your project name included in the full suite.
  Custom changes quoted per job.

## Who it's for

Startups launching a token, artists & NFT creators, freelance
platforms, DAOs & communities, teams sharing a treasury, DeFi
projects, game & raffle sites, and anyone who needs a proven
contract without building from scratch.

## New avenues — 250 more contracts

AI agents, robotics, space, music, film, sports, health, education, agriculture, energy, transport, aviation, maritime, defence logistics (non-weapon), fashion, food, hospitality, tourism, dating, pets, children's education (educational only), elderly care, disability support, environment, and legal — 10 contracts each. See `INDEX.md` for the full list.

## Honest note

These contracts are **unaudited** and sold as a starting point.
They need an independent security audit and testnet testing
before any real funds or real users touch them. No guarantee.
Nothing here is deployed — deployment is agreed with the buyer.
The lottery uses pseudo-randomness in the demo — production
must use Chainlink VRF. The stablecoin uses a fixed demo ETH
rate — production must use a live price oracle. The bridge
uses a single trusted relayer in the demo — production needs
validators / oracles and a full audit.

## Buy

Contact Joel Garland to buy a contract or the full suite.
Payment and delivery are agreed directly with the buyer.

## The 500-contract library — 17 avenues

50 tokens, 45 NFTs, 30 staking, 20 lending, 20 AMM, 15 yield vaults,
35 payments, 35 DAO/governance, 35 marketplace, 45 gaming, 30 fundraising,
35 real-world assets, 30 identity, 25 social/AI, 20 insurance,
20 bridge/oracle, 10 charity. See INDEX.md for every contract.

## Originals — 30 ideas no one else has designed

Sleep-to-earn, kindness rewards, time-capsule inheritance, weather bets,
lost-and-found bounties, breakup splits, pet care trusts, Mars colony
shares, AI agent hiring, meme burn parties, silent secret auctions,
dream journals, expiry food swaps, lucky pennies — and 16 more.
Each original is also sold separately in `packages/`.

## Buy a single contract

50 separate packages are ready to sell on their own — the top 20 core
contracts and all 30 originals. Each package has its own `.sol` file,
one-page README and price tag, in `packages/<ContractName>/`.
