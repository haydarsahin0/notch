# STAMP (`$STMP`)

**An open-source Base community token built for early indie GitHub builders (5–100 stars).**

- **Fixed Supply:** `10,000,000 STMP` minted once at deployment. No `mint()` function exists. No staking complexity.
- **Gift Rule:** `1 ★ = 1 $STMP` for original, public, solo-developer GitHub repositories with **5 to 100 stars** (max 3 repos per GitHub user, once per immutable `repoId`).
- **On-Chain Holder & Buy/Sell Panel:** [`web/panel.html`](web/panel.html) reads Base Mainnet `Transfer` events directly via public RPC (0 cost) to track your wallet balance, every gifted developer address, all current holders, who accumulated more (`+`), and who sold (`-`).

---

## Tokenomics (Fixed 10,000,000 STMP)

| Allocation | Amount | Share | Contract / Purpose |
|---|---:|---:|---|
| **Star Claim Vault** | `6,500,000 STMP` | 65% | [`StarClaim.sol`](contracts/src/StarClaim.sol) — `1 ★ = 1 STMP` for 5–100★ repos |
| **Community & Direct Gifts Wallet** | `2,500,000 STMP` | 25% | Direct gifts to builders & community treasury |
| **Founder Allocation** | `1,000,000 STMP` | 10% | [`FounderVesting.sol`](contracts/src/FounderVesting.sol) — 12-month linear on-chain vesting |

---

## Repository Layout

```text
stamp/
├── contracts/
│   ├── src/
│   │   ├── StampToken.sol       # Fixed 10M ERC-20 + Permit + Burnable (no mint)
│   │   ├── StarClaim.sol        # EIP-712 claim: 5–100 stars, 1★=1 STMP, anti-sybil cap
│   │   └── FounderVesting.sol   # OpenZeppelin 12-month linear vesting wallet
│   ├── script/DeployBase.s.sol  # One-command Base Mainnet / Base Sepolia deploy
│   └── test/StampProtocol.t.sol # Full Foundry test suite
├── api/
│   └── voucher-worker.mjs       # Free Cloudflare Worker for GitHub OAuth + EIP-712 signing
├── web/
│   ├── index.html               # Builder Passport Claim UI
│   └── panel.html               # Live Base Mainnet Holder, Gift & Buy/Sell Tracking Panel
└── radar/
    └── hunt_mini_repos.py       # 0-cost `gh api` radar for active 5–100 star indie builders
```

---

## Quickstart

### 1. Run Smart Contract Tests (Foundry)

```bash
cd contracts
forge install foundry-rs/forge-std OpenZeppelin/openzeppelin-contracts@v5.1.0 --no-git
forge test -vvv
```

### 2. Deploy to Base Mainnet (~$1–2 ETH gas)

```bash
export BASE_RPC_URL="https://mainnet.base.org"
export BASESCAN_API_KEY="your_basescan_key"
export DEPLOYER_PRIVATE_KEY="0x..."
export VERIFIER_ADDRESS="0x..."
export TREASURY_ADDRESS="0x..."      # Your community/direct-gift wallet (2.5M STMP)
export FOUNDER_BENEFICIARY="0x..."   # 12-month linear vesting recipient (1M STMP)

cd contracts
forge script script/DeployBase.s.sol --rpc-url base --broadcast --verify
```

### 3. Open the Tracking Panel

Open `web/panel.html` (or deploy `web/` to GitHub Pages), paste your deployed `StampToken` contract address and your wallet address, and click **"Base'den Canlı Çek"** to inspect all holders, gifted addresses, buyers, and sellers live on Base.

### 4. Find Active 5–100 Star Indie Builders (0 Cost)

```bash
python3 radar/hunt_mini_repos.py --min-stars 5 --max-stars 100 --limit 15
```

---

## License

MIT
