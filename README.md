© 2026 Joel Garland / Xgo — All rights reserved. Do not copy, redistribute or use commercially without permission.

# Xgo Smart Contracts

A library of 800 Solidity smart-contract starters by Joel Garland — 20 core contracts, 500 library contracts across 17 avenues, 30 original ideas designed by Joel Garland, and 250 more across 25 new avenues.
Self-contained Solidity 0.8.x — no external dependencies to install
(no OpenZeppelin imports; the ERC20 / ERC721 logic is written in-file
so each contract compiles on its own).

**Status:** The 20 core contracts compile clean with solc 0.8.24 (checked 10 Dec 2026). A 34-file sample of the 500 library contracts (2 per avenue) was compile-checked with solc 0.8.24 on 10 Dec 2026 — 34/34 passed. All 30 originals were compile-checked — 30/30 passed. The remaining library files were generated from the same proven templates and were NOT individually compile-checked; check any file before selling it. A 25-file sample of the 250 new-avenue contracts (1 per new avenue) was compile-checked with solc 0.8.24 on 10 Dec 2026 — 25/25 passed.

## ⚠️ Important — read before selling or using

- **UNAUDITED.** These contracts have NOT been independently security-audited.
- Demo / educational use only. They **must** have an independent security
  audit before any real funds or real users touch them.
- No guarantee of any kind. The buyer is responsible for audit, testing,
  and legal compliance in their jurisdiction.
- Nothing here is deployed to any chain. No real money was used.

## Contracts

| # | Contract | What it does | Who it's for | Guide price |
|---|----------|--------------|--------------|-------------|
| 1 | `01-GarlandToken.sol` — GarlandToken | ERC20 token, fixed initial supply, owner mint, burn, transfer/approve | Startups, creators launching a token | AUD $300–500 / USD $200–350 |
| 2 | `02-GarlandNFT.sol` — GarlandNFT | ERC721 NFT collection, max supply 10,000, mint price, per-wallet limit, owner withdraw | Artists, game projects, brands | AUD $500–800 / USD $350–550 |
| 3 | `03-GarlandEscrow.sol` — GarlandEscrow | Buyer funds escrow, seller delivers, buyer releases or arbiter resolves disputes / refunds | Freelance platforms, marketplaces | AUD $700–1,200 / USD $500–800 |
| 4 | `04-GarlandStaking.sol` — GarlandStaking | Stake ERC20, earn rewards over time, claim rewards | Token projects, DeFi, communities | AUD $1,000–1,800 / USD $700–1,200 |
| 5 | `05-GarlandMarketplace.sol` — GarlandMarketplace | List an asset at a fixed ETH price, buy it, 2.5% platform fee to owner | NFT marketplaces, game-item shops | AUD $700–1,200 / USD $500–800 |
| 6 | `06-GarlandVesting.sol` — GarlandVesting | Lock ERC20 with cliff + linear release, owner can revoke unreleased tokens | Token projects vesting team/investor tokens | AUD $500–900 / USD $350–600 |
| 7 | `07-GarlandMultiSig.sol` — GarlandMultiSig | Shared wallet, 2-of-3 (configurable) owners must confirm before a transaction executes | Teams, DAOs, shared treasuries | AUD $800–1,500 / USD $550–1,000 |
| 8 | `08-GarlandCrowdsale.sol` — GarlandCrowdsale | Sell tokens for ETH, soft/hard cap, time window, refunds if soft cap missed | Token presales / community raises | AUD $800–1,500 / USD $550–1,000 |
| 9 | `09-GarlandPaymentSplitter.sol` — GarlandPaymentSplitter | Split incoming ETH and ERC20 tokens between payees by shares | Teams, collaborators, royalties | AUD $400–700 / USD $250–500 |
| 10 | `10-GarlandDAO.sol` — GarlandDAO | Token holders propose, vote by token balance, owner executes passing proposals | DAOs, communities, clubs | AUD $700–1,200 / USD $500–800 |
| 11 | `11-GarlandLottery.sol` — GarlandLottery | Buy a ticket with ETH, owner draws a winner who takes the pot (5% fee) | Game projects, raffles, giveaways | AUD $600–1,000 / USD $400–700 |
| 12 | `12-GarlandGovernanceToken.sol` — GarlandGovernanceToken | ERC20 token with voting power and delegation | DAOs, communities, token voting | AUD $800–1,400 / USD $550–950 |
| 13 | `13-GarlandStablecoin.sol` — GarlandStablecoin | Stablecoin pegged 1:1, minted against ETH collateral, redeemable | Payment projects, stores, communities | AUD $1,000–1,800 / USD $700–1,200 |
| 14 | `14-GarlandFlashLoan.sol` — GarlandFlashLoan | Borrow ETH, use it, repay + 0.09% fee in one transaction | DeFi projects, arbitrage / trading tools | AUD $1,000–2,000 / USD $700–1,300 |
| 15 | `15-GarlandYieldFarm.sol` — GarlandYieldFarm | Deposit a token, earn yield per block, harvest rewards | DeFi projects, token launches | AUD $1,000–1,800 / USD $700–1,200 |
| 16 | `16-GarlandInsurance.sol` — GarlandInsurance | Pay a premium for cover, members vote on claims, pool pays out | DeFi cover projects, mutual insurance | AUD $900–1,600 / USD $600–1,100 |
| 17 | `17-GarlandAuction.sol` — GarlandAuction | English auction — bids rise, highest bidder wins, losers withdraw | NFT marketplaces, art / collectibles | AUD $600–1,100 / USD $400–750 |
| 18 | `18-GarlandRoyaltyNFT.sol` — GarlandRoyaltyNFT | ERC721 NFT with on-chain royalties (EIP-2981 style, 5%) | Artists, musicians, creators | AUD $600–1,100 / USD $400–750 |
| 19 | `19-GarlandBridge.sol` — GarlandBridge | Lock a token, mint a wrapped copy on the other side (relayer demo) | Cross-chain projects, multi-chain launches | AUD $1,000–2,000 / USD $700–1,300 |
| 20 | `20-GarlandIdentity.sol` — GarlandIdentity | On-chain identity / KYC attestation registry, levels 1–3, revoke | Exchanges, marketplaces, DAOs | AUD $700–1,300 / USD $500–900 |

## Suggested pricing

- **Single contract:** AUD $300–2,000 (see table above)
- **Any 3 contracts:** AUD $1,500
- **Suite (first 10 contracts):** **AUD $4,999 / USD $3,300** — one-off, rebrand included
- **Full suite (all 20 core contracts):** **AUD $7,999 / USD $5,300** — one-off, rebrand included
- **FULL LIBRARY (all 800 contracts):** **AUD $24,999 / USD $16,500** — one-off, rebrand included
- Customisation (name, supply, fees, branding) is extra, quoted per job.

Prices are guides based on typical CodeCanyon / freelance rates for
simple contracts ($200–500) and complex contracts ($1,000–2,500).
Final price is agreed directly with the buyer.

## How to use

1. Pick a contract in `contracts/`.
2. Compile: `npx solc@0.8.24 --bin contracts/<file>.sol`
3. Test on a testnet (e.g. Sepolia) with test ETH only.
4. Get an independent audit before mainnet / real funds.
5. Deploy with the buyer's parameters (name, supply, fees, owners).

## Files

- `contracts/` — the 20 `.sol` files, each with a header comment
  (name, purpose, buyer, price guide, audit warning)
- `SALES-SHEET.md` — one-page sales sheet for buyers
- `README.md` — this file


## Library — 500 contracts across 17 avenues

Generated from proven templates with varied parameters (names, supplies,
fees, limits, features). Each file is self-contained Solidity 0.8.20 with
a header comment (name, purpose, buyer, price, audit warning).

| Avenue | Folder | Count |
|---|---|---|
| Tokens (ERC20 variants) | `contracts/tokens/` | 50 |
| NFTs (ERC721 variants) | `contracts/nfts/` | 45 |
| DeFi staking | `contracts/defi-staking/` | 30 |
| DeFi lending | `contracts/defi-lending/` | 20 |
| DeFi AMM / DEX | `contracts/defi-amm/` | 20 |
| DeFi yield vaults | `contracts/defi-yield/` | 15 |
| Payments (splitter / subscription) | `contracts/payments/` | 35 |
| DAO / governance / multi-sig | `contracts/dao-governance/` | 35 |
| Marketplace / auction / escrow | `contracts/marketplace/` | 35 |
| Gaming / lottery / prediction | `contracts/gaming/` | 45 |
| Fundraising (crowdsale / vesting) | `contracts/fundraising/` | 30 |
| Real-world assets | `contracts/real-world-assets/` | 35 |
| Identity / registry | `contracts/identity/` | 30 |
| Social / AI / tipping | `contracts/social-ai/` | 25 |
| Insurance / cover pools | `contracts/insurance/` | 20 |
| Bridge / oracle | `contracts/bridge-oracle/` | 20 |
| Charity / donations | `contracts/charity/` | 10 |

## New avenues — 250 contracts (10 Dec 2026)

| Avenue | Folder | Count |
|---|---|---|
| AI agents | `contracts/ai-agents/` | 10 |
| Robotics | `contracts/robotics/` | 10 |
| Space | `contracts/space/` | 10 |
| Music | `contracts/music/` | 10 |
| Film | `contracts/film/` | 10 |
| Sports | `contracts/sports/` | 10 |
| Health | `contracts/health/` | 10 |
| Education | `contracts/education/` | 10 |
| Agriculture | `contracts/agriculture/` | 10 |
| Energy | `contracts/energy/` | 10 |
| Transport | `contracts/transport/` | 10 |
| Aviation | `contracts/aviation/` | 10 |
| Maritime | `contracts/maritime/` | 10 |
| Defence logistics (non-weapon) | `contracts/defence-logistics/` | 10 |
| Fashion | `contracts/fashion/` | 10 |
| Food | `contracts/food/` | 10 |
| Hospitality | `contracts/hospitality/` | 10 |
| Tourism | `contracts/tourism/` | 10 |
| Dating | `contracts/dating/` | 10 |
| Pets | `contracts/pets/` | 10 |
| Children's education (educational only, no financial products for minors) | `contracts/children-education/` | 10 |
| Elderly care | `contracts/elderly-care/` | 10 |
| Disability support | `contracts/disability-support/` | 10 |
| Environment | `contracts/environment/` | 10 |
| Legal | `contracts/legal/` | 10 |

Templates: on-chain registry, escrow (buyer funds / provider delivers / arbiter release-or-refund), and subscription (pay per 30-day period, cancel any time). Defence is logistics only — no weapons. Children's education is educational only — no financial products for minors.

## Originals — 30 out-of-the-box contracts

Truly original ideas no one else has designed, in `contracts/originals/`:
sleep-to-earn (GarlandDreamSleep), kindness rewards (GarlandKindnessRewards),
time-capsule inheritance (GarlandTimeCapsule), weather bets (GarlandWeatherBet),
lost-and-found bounties (GarlandLostAndFound), breakup splits
(GarlandBreakupSplit), pet care trusts (GarlandPetCareTrust), Mars colony
shares (GarlandMarsColony), AI agent hiring (GarlandAIAgentHiring),
meme burn parties (GarlandMemeBurnParty), silent auctions for a secret
(GarlandSilentSecretAuction), and 19 more — see `INDEX.md` for the full list.
Each original has a header explaining what makes it original.

## Separate packages — sell each contract on its own

`packages/` has 50 separate sellable packages — the top 20 core contracts
and all 30 originals. Each package folder (`packages/<ContractName>/`)
contains the contract's `.sol` file, a one-page README, and a PRICE.txt.
The full library index, with package links, is in `INDEX.md`.

## Contribute

Want to help add to this project? See [CONTRIBUTING.md](CONTRIBUTING.md). Contributions are welcome via pull request and are licensed to Joel Garland / Xgo — see CONTRIBUTING.md for details.
