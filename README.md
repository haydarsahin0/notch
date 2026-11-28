# STAMP (`$STMP`)

**An open-source Base community token built for early indie GitHub builders (5–100 stars).**

- **Fixed Supply:** `10,000,000 STMP` minted once at deployment. No `mint()` function exists.
- **Claim Rule:** `1 ★ = 1 $STMP` for original, public, solo-developer GitHub repositories with **5 to 100 stars** (max 3 repos per GitHub user, once per immutable `repoId`).
- **Staking & Repo Spotlight:** Stake `$STMP` with **zero lockup** to earn non-inflationary epoch rewards from the 2.5M reward pool *and* direct spotlight weight to another small builder's repository.
- **No presale. No PR spam.** Developers verify ownership via GitHub OAuth and claim voluntarily.

---

## Tokenomics (Fixed 10,000,000 STMP)

| Allocation | Amount | Share | Contract / Purpose |
|---|---:|---:|---|
| **Star Claim Vault** | `5,000,000 STMP` | 50% | [`StarClaim.sol`](contracts/src/StarClaim.sol) — `1 ★ = 1 STMP` for 5–100★ repos |
| **Staking & Spotlight Pool** | `2,500,000 STMP` | 25% | [`RepoStaking.sol`](contracts/src/RepoStaking.sol) — zero-lockup staking rewards + repo spotlight |
| **Community Treasury** | `1,500,000 STMP` | 15% | Transparent community grants & builder events |
| **Founder Allocation** | `1,000,000 STMP` | 10% | [`FounderVesting.sol`](contracts/src/FounderVesting.sol) — 12-month linear on-chain vesting |

---

## Repository Layout

```text
stamp/
├── contracts/
│   ├── src/
│   │   ├── StampToken.sol       # Fixed 10M ERC-20 + Permit + Burnable (no mint)
│   │   ├── StarClaim.sol        # EIP-712 claim: 5–100 stars, 1★=1 STMP, anti-sybil cap
│   │   ├── RepoStaking.sol      # Zero-lockup reward staking + repoId spotlight ledger
│   │   └── FounderVesting.sol   # OpenZeppelin 12-month linear vesting wallet
│   ├── script/DeployBase.s.sol  # One-command Base Mainnet / Base Sepolia deploy
│   └── test/StampProtocol.t.sol # Full Foundry test suite
├── api/
│   └── voucher-worker.mjs       # Free Cloudflare Worker for GitHub OAuth + EIP-712 signing
├── web/
│   └── index.html               # Static Claim & Repo Spotlight Ledger UI (GitHub Pages ready)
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
export VERIFIER_ADDRESS="0x..."      # Public address of your Cloudflare Worker signer
export TREASURY_ADDRESS="0x..."      # Multisig or treasury address
export FOUNDER_BENEFICIARY="0x..."   # 12-month linear vesting recipient

cd contracts
forge script script/DeployBase.s.sol \
  --rpc-url base \
  --broadcast \
  --verify
```

*(Dry-run on Base Sepolia first by switching `--rpc-url base_sepolia`.)*

### 3. Deploy the Free GitHub Verifier API (Cloudflare Workers)

```bash
cd api
npm install
wrangler secret put GITHUB_CLIENT_ID
wrangler secret put GITHUB_CLIENT_SECRET
wrangler secret put VERIFIER_PRIVATE_KEY
wrangler secret put STAR_CLAIM_ADDRESS
wrangler deploy
```

### 4. Find Active 5–100 Star Indie Builders (0 Cost)

```bash
python3 radar/hunt_mini_repos.py --min-stars 5 --max-stars 100 --limit 15
```

---

## License

MIT — open-source and auditable by anyone.
