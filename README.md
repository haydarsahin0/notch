<div align="center">

<a href="https://notchprotocol.org">
  <img src="web/hero-banner.png" alt="NOTCH ($NTCH) — On-Chain Recognition Protocol for Early GitHub Builders" width="100%" />
</a>

<br/>

**English** · [Türkçe](README.tr.md) · [简体中文](README.zh-CN.md)

<br/>

[![NOTCH Live Badge](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?theme=dark&v=2)](https://notchprotocol.org/#passport)

[![Contracts CI](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml/badge.svg)](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml)
[![Deploy GitHub Pages](https://github.com/haydarsahin0/notch/actions/workflows/pages.yml/badge.svg)](https://github.com/haydarsahin0/notch/actions/workflows/pages.yml)
[![Solidity 0.8.24](https://img.shields.io/badge/Solidity-0.8.24-191512?style=flat-square)](contracts/foundry.toml)
[![Network: Base](https://img.shields.io/badge/Network-Base%20Mainnet%20(8453)-0052FF?style=flat-square)](https://base.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-B3261E?style=flat-square)](LICENSE)

[**🌐 notchprotocol.org**](https://notchprotocol.org) · [**Claim Your 5–100 ★ `$NTCH`**](https://notchprotocol.org/#passport) · [**Buy `$NTCH` on Uniswap**](https://app.uniswap.org/swap?chain=base&inputCurrency=ETH&outputCurrency=0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**DexScreener**](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**GeckoTerminal**](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee)

</div>

---

## Why NOTCH Exists

Most open-source funding and crypto incentives only notice repositories after they pass 5,000 stars or raise venture capital. **NOTCH (`$NTCH`)** is built for the earliest stage — solo developers shipping real tools with **5 to 100 stars**.

- **Simple rule:** Every eligible original repository receives **`1 $NTCH` per GitHub star** (`5–100 $NTCH`) plus a live archival **`Notched at ★XX`** SVG badge for its `README.md`.
- **No PR spam:** We never open automated pull requests on developer repos. Builders verify ownership voluntarily via GitHub OAuth or receive direct gifts from the locked vault.
- **No black boxes:** Every vault, timelock, vesting schedule, and fee-burn contract is open-source Solidity (`0.8.24`) built on OpenZeppelin v5 and tested automatically on every commit via Foundry CI.

---

## Architecture & Token Flow

```mermaid
flowchart LR
    MINT["NotchToken.sol\n10,000,000 $NTCH\n(Fixed Supply · No Mint · 0% Tax)"]

    MINT -->|"30% · 3,000,000"| GIFT["BuilderGiftVault.sol\n5–100★ Repos (1★ = 1 NTCH)\nDaily Cap 5k · No Self-Withdraw"]
    MINT -->|"5% · 500,000"| LP0["Genesis Uniswap Pool\n1% Fee Tier (Base Mainnet)"]
    MINT -->|"5% · 500,000"| DEV["Dev / Ops Wallet\nImmediate Builder Share"]
    MINT -->|"50% · 5,000,000"| LPV["LiquidityTrancheVault.sol\n10 × 500k Tranches\n30-Day Cooldown + 48h Timelock"]
    MINT -->|"10% · 1,000,000"| VEST["FounderVesting.sol\n12-Month Linear Vesting"]

    GIFT -->|"5–100 $NTCH"| BUILDERS["Indie GitHub Builders\n+ Live README SVG Badge"]
    LPV -->|"48h Public Notice\nLP Destination Only"| LP0
    LP0 -->|"1% Swap Fees"| SPLIT["NotchFeeSplitter.sol\nPermissionless Split"]
    SPLIT -->|"15% Permanent Burn"| BURN["0x000...000\nDeflationary Supply"]
    SPLIT -->|"85% Protocol Fees"| FEE["Fee Recipient Wallet"]
```

---

## Tokenomics (`10,000,000` Fixed Initial Supply)

| Allocation | Amount | Share | Smart Contract | Enforced On-Chain Rule |
|---|---:|---:|---|---|
| **Builder Gift Vault** | `3,000,000 NTCH` | 30% | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol) | `5–100 ★` bounds, 1 claim per `repoId`, max 3 repos/user, `5,000 NTCH/day` cap, founder self-transfer blocked |
| **Liquidity Tranche Vault** | `5,000,000 NTCH` | 50% | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) | Max `500,000 NTCH` per tranche, `30-day` cooldown, mandatory `48-hour` public timelock, whitelisted LP destination only |
| **Founder Vesting** | `1,000,000 NTCH` | 10% | [`FounderVesting.sol`](contracts/src/FounderVesting.sol) | Audited OpenZeppelin `VestingWallet` unlocking linearly over 365 days |
| **Genesis Liquidity** | `500,000 NTCH` | 5% | Uniswap (`1%` fee tier) | Initial active liquidity + single-sided upper price band on Base |
| **Dev / Ops Wallet** | `500,000 NTCH` | 5% | Deployer EOA | Immediate builder/operations reserve |

---

## Don't Trust — Verify (Security Proofs)

Every anti-rug and fairness guarantee is enforced directly in Solidity rather than promised in prose:

| Guarantee | Proof in Code |
|---|---|
| **No hidden minting** | [`NotchToken.sol`](contracts/src/NotchToken.sol) mints `10_000_000 ether` once in the constructor; no `mint()` function exists anywhere. |
| **Zero transfer tax / Uniswap v3 & v4 safe** | Pure OpenZeppelin `ERC20` + `ERC20Permit` + `ERC20Burnable` — no custom transfer hooks, no blacklists, no honeypot logic. |
| **Founder cannot drain the 3M Builder Gift Vault** | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol) reverts with `SelfTransferForbidden()` if `recipient == owner()` or `verifier`, enforces `5 <= stars <= 100`, and caps daily outflow at `5,000 NTCH`. |
| **No surprise liquidity dumps** | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) enforces a `30-day` cooldown, `500k` cap, and `48-hour` public `TrancheQueued` timelock before any LP top-up. |
| **Verifiable 15% permanent fee burn** | [`NotchFeeSplitter.sol`](contracts/src/NotchFeeSplitter.sol) lets *anyone* call `distributeNtch()` to burn `15%` (`1500 bps`) permanently via `burn()` and route `85%` to `feeRecipient`. |
| **Automated CI tests on every commit** | [`NotchProtocol.t.sol`](contracts/test/NotchProtocol.t.sol) runs via [Contracts CI](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml) using Foundry + OpenZeppelin v5.1.0. |

---

## Base Mainnet Contract Registry

> Deployed live on **Base Mainnet (`Chain ID: 8453`)** at Block **`#63502522`**.

| Contract | Base Mainnet Address (`Chain ID: 8453`) | Explorers |
|---|---|---|
| **NotchToken (`$NTCH`)** | `0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b` | [BaseScan](https://basescan.org/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [Blockscout](https://base.blockscout.com/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) |
| **BuilderGiftVault (`3,000,000 NTCH`)** | `0xa9af4c22e4ecdf6caee7be61aabd250c9d956314` | [BaseScan](https://basescan.org/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) · [Blockscout](https://base.blockscout.com/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) |
| **LiquidityTrancheVault (`5,000,000 NTCH`)** | `0x174499bc48828c84e22d4f04d58f592d5f09c772` | [BaseScan](https://basescan.org/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) · [Blockscout](https://base.blockscout.com/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) |
| **FounderVesting (`1,000,000 NTCH`)** | `0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb` | [BaseScan](https://basescan.org/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) · [Blockscout](https://base.blockscout.com/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) |
| **NotchFeeSplitter (`15% Burn / 85% Fee`)** | `0xb3a193f72a7676224871627db081e569b8cd1534` | [BaseScan](https://basescan.org/address/0xb3a193f72a7676224871627db081e569b8cd1534) · [Blockscout](https://base.blockscout.com/address/0xb3a193f72a7676224871627db081e569b8cd1534) |
| **NotchGenesisFactory** | `0x24f7ecb835b8ef053ae8875555f49dc5682c877a` | [BaseScan](https://basescan.org/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) · [Blockscout](https://base.blockscout.com/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) |
| **Uniswap v3 Genesis LP (`ETH/NTCH · 1%`)** | `0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee` (`LP #6699964`) | [Uniswap LP](https://app.uniswap.org/positions/v3/base/6699964) · [DexScreener](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [GeckoTerminal](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee) |

---

## What's Inside This Repo

1. **Public Site, Tokenomics & Live README Badge** ([`web/index.html`](web/index.html) → [Live](https://notchprotocol.org/))
   - Manifesto, immutable `10,000,000 $NTCH` tokenomics, Solidity security proofs, live Base Mainnet registry, 1-click wallet import, and archival SVG badge generator (`NOTCHED AT ★38 · 38 $NTCH`).
2. **Auditable Solidity Smart Contracts & Foundry Suite** ([`contracts/src/`](contracts/src/))
   - All 5 protocol contracts + [`NotchGenesisFactory.sol`](contracts/src/NotchGenesisFactory.sol) compiled and tested on every commit in GitHub Actions with OpenZeppelin v5.1.0.
3. **Live SVG Badge & EIP-712 Verifier Worker** ([`api/voucher-worker.mjs`](api/voucher-worker.mjs))
   - Zero-cost Cloudflare Worker serving dynamic archival SVG badges and GitHub OAuth EIP-712 claim vouchers.
4. **0-Cost `5–100 ★` Indie Builder Radar** ([`radar/hunt_mini_repos.py`](radar/hunt_mini_repos.py))
   - Uses authenticated `gh api` to discover active solo-developer repositories (5–100 stars, original non-forks) and draft respectful 1-on-1 outreach messages.

---

## Local Development & Verification

```bash
# 1. Build and run the full Foundry smart contract test suite
cd contracts
forge install foundry-rs/forge-std OpenZeppelin/openzeppelin-contracts@v5.1.0 --no-git
forge test -vvv

# 2. Run the 0-cost 5–100 star indie builder radar
cd ..
python3 radar/hunt_mini_repos.py --min-stars 5 --max-stars 100 --limit 15

# 3. Deploy the free Cloudflare Worker verifier & live SVG badge API
cd api
npm install
wrangler deploy
```

---

## Archival README SVG Badge

Every notched repository gets a live archival SVG badge hosted on `api.notchprotocol.org` (supports both `?theme=light` and `?theme=dark`):

| Theme | Live Preview | Markdown |
|---|---|---|
| **Archival Paper (Light)** | [![NOTCH Light](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=light&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/OWNER/REPO.svg?stars=38)](https://notchprotocol.org)`` |
| **Obsidian (Dark)** | [![NOTCH Dark](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=dark&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/OWNER/REPO.svg?stars=38&theme=dark)](https://notchprotocol.org)`` |

---

## Roadmap & Open Contributions

We build NOTCH in the open with the community. Want to help? Check our [`good first issue`](https://github.com/haydarsahin0/notch/labels/good%20first%20issue) list or [claim your 5–100 ★ repo live](https://notchprotocol.org/#passport).

- [x] Immutable 10,000,000 `$NTCH` ERC-20 + 5 Solidity vault contracts deployed & verified on Base Mainnet (`Block #63502522`)
- [x] Live Uniswap v3 Full Range `1%` pool (`LP #6699964`) + `notchprotocol.org` HTTPS launch
- [x] Live GitHub OAuth EIP-712 self-claim worker (`api.notchprotocol.org`) + dark/light README SVG badge themes
- [ ] First 50 solo GitHub builders (`5–100 ★`, maintainer `< 1,000 ★` max repo) onboarded & badged
- [ ] Community-triggered first `NotchFeeSplitter` 15% permanent on-chain burn event

## Security & Contributing

- Found a bug or contract vulnerability? See [SECURITY.md](SECURITY.md).
- Want to improve the contracts, badge engine, or indie radar? See [CONTRIBUTING.md](CONTRIBUTING.md) and open issues.

## Star History

<a href="https://star-history.com/#haydarsahin0/notch&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=haydarsahin0/notch&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=haydarsahin0/notch&type=Date" />
   <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=haydarsahin0/notch&type=Date" />
 </picture>
</a>

## License

Released under the [MIT License](LICENSE).
