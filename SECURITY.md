**English** · [Türkçe](SECURITY.tr.md) · [简体中文](SECURITY.zh-CN.md)

# Security Policy

## Scope

All smart contracts in [`contracts/src/`](contracts/src/) are open-source, immutable after deployment, and built on audited OpenZeppelin Contracts v5.1.0:

- `NotchToken.sol` — Fixed 10M ERC-20 (`ERC20`, `ERC20Permit`, `ERC20Burnable`), zero minting, zero transfer tax.
- `BuilderGiftVault.sol` — `Ownable2Step`, `Pausable`, `ReentrancyGuard`, EIP-712 signature verification, daily cap, self-transfer guard.
- `LiquidityTrancheVault.sol` — `Ownable2Step`, `ReentrancyGuard`, 30-day cooldown, mandatory 48-hour public timelock.
- `NotchFeeSplitter.sol` — `Ownable2Step`, `ReentrancyGuard`, permissionless 15% burn / 85% fee split.
- `FounderVesting.sol` — OpenZeppelin `VestingWallet` (365-day linear vesting).

## Reporting a Vulnerability

Please **do not** open a public GitHub issue for an unpatched security vulnerability.
Instead, use GitHub's private vulnerability reporting tab on this repository or reach out directly to `@haydarsahin0` with:
- Affected contract & function
- Minimal Foundry proof-of-concept test reproducing the issue
- Suggested mitigation
