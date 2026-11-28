# NOTCH (`$NTCH`)

**An open-source Base community token built for early indie GitHub builders (5–100 stars).**

- **Fixed Initial Supply:** `10,000,000 NTCH` minted once at deployment. Zero `mint()` function, zero transfer tax (100% Uniswap v3 safe), `ERC20Burnable`.
- **Builder Gift Rule (`30%`):** `1 ★ = 1 $NTCH` for original, public, solo-developer GitHub repositories with **5 to 100 stars** (max 3 repos per GitHub user, once per immutable `repoId`, daily vault cap `5,000 NTCH`, founder self-withdrawal blocked on-chain).
- **Democratic Liquidity (`60%`):** `5%` opens the initial Uniswap v3 `1%` fee pool; `55%` is locked in `LiquidityTrancheVault` (max `500k NTCH` per 30 days, mandatory **48-hour public timelock**, strictly to the whitelisted LP manager — never dumped into spot bids).
- **15% Fee Burn / 85% Fee Wallet (`NotchFeeSplitter`):** `15%` of collected Uniswap v3 `$NTCH` pool fees are permanently burned on-chain; `85%` go to the configured fee wallet.
- **Live GitHub README Badge:** Every notched repository gets an archival SVG badge (`NOTCHED AT ★38 · 38 $NTCH`) served from `/badge/:owner/:repo.svg`.
- **On-Chain Holder & Buy/Sell Panel:** [`web/panel.html`](web/panel.html) reads Base Mainnet `Transfer` events via public RPC (0 cost) to track your wallet, every gifted repo, live burns, who accumulated more (`+`), and who sold (`-`).

---

## Tokenomics (10,000,000 NTCH Fixed Supply, Deflationary via 15% Fee Burn)

| Allocation | Amount | Share | Contract / Rule |
|---|---:|---:|---|
| **Builder Gift Vault** | `3,000,000 NTCH` | 30% | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol) — `1 ★ = 1 NTCH` (5–100★), daily cap `5,000 NTCH`, no self-withdrawal |
| **Genesis Liquidity (Uniswap v3 1%)** | `500,000 NTCH` | 5% | Initial active pool + single-sided upper liquidity band |
| **Liquidity Tranche Vault** | `5,500,000 NTCH` | 55% | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) — 11 × `500k` tranches, 30-day cooldown + 48h public timelock |
| **Founder Allocation** | `1,000,000 NTCH` | 10% | [`FounderVesting.sol`](contracts/src/FounderVesting.sol) — 12-month linear on-chain vesting |

---

## Repository Layout

```text
notch/
├── contracts/
│   ├── src/
│   │   ├── NotchToken.sol             # Pure 10M ERC-20 + Permit + Burnable (no mint, no tax)
│   │   ├── BuilderGiftVault.sol       # 3M vault: GitHub EIP-712 claim + founder direct gift (5–100★)
│   │   ├── LiquidityTrancheVault.sol  # 5.5M vault: 500k cap, 30d cooldown, 48h timelock -> LP only
│   │   ├── NotchFeeSplitter.sol       # Permissionless 15% permanent NTCH burn / 85% fee wallet
│   │   └── FounderVesting.sol         # OpenZeppelin 12-month linear vesting wallet (1M NTCH)
│   ├── script/DeployBase.s.sol        # One-command Base Mainnet / Base Sepolia deploy
│   └── test/NotchProtocol.t.sol       # Full Foundry test suite (CI verified)
├── api/
│   └── voucher-worker.mjs             # Free Cloudflare Worker: GitHub OAuth + EIP-712 + live SVG badge
├── web/
│   ├── index.html                     # Builder Passport Claim + Live README Badge Generator
│   └── panel.html                     # Live Base Mainnet Holder, Burn, Gift & Buy/Sell Panel
└── radar/
    └── hunt_mini_repos.py             # 0-cost `gh api` radar for active 5–100 star indie builders
```

---

## Quickstart

### 1. Run Smart Contract Tests (Foundry)

```bash
cd contracts
forge install foundry-rs/forge-std OpenZeppelin/openzeppelin-contracts@v5.1.0 --no-git
forge test -vvv
```

### 2. Deploy to Base Mainnet (~$5 ETH gas)

Fill `.env` from `.env.example`, then:

```bash
cd contracts
forge script script/DeployBase.s.sol --rpc-url base --broadcast --verify
```

### 3. Deploy the Free Verifier & Badge Worker (Cloudflare Workers)

```bash
cd api
npm install
wrangler secret put GITHUB_CLIENT_ID
wrangler secret put GITHUB_CLIENT_SECRET
wrangler secret put VERIFIER_PRIVATE_KEY
wrangler secret put BUILDER_GIFT_VAULT_ADDRESS
wrangler deploy
```

### 4. Find Active 5–100 Star Indie Builders (0 Cost)

```bash
python3 radar/hunt_mini_repos.py --min-stars 5 --max-stars 100 --limit 15
```

---

## License

MIT
