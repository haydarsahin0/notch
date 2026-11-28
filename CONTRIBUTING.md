**English** · [Türkçe](CONTRIBUTING.tr.md) · [简体中文](CONTRIBUTING.zh-CN.md)

# Contributing to NOTCH (`$NTCH`)

Contributions to the smart contracts, Base RPC tracking panel, live README SVG badge worker, and builder radar are welcome.

## Guidelines

1. **Smart contracts (`contracts/src/`):**
   - Keep `NotchToken.sol` strictly free of transfer taxes, blacklists, or post-deploy mint functions.
   - Add Foundry unit tests in `contracts/test/NotchProtocol.t.sol` for every state transition or revert condition.
   - Run `forge test -vvv` before opening a pull request.
2. **Web app (`web/`):**
   - Keep `web/index.html` and `web/panel.html` zero-dependency static files compatible with GitHub Pages and mobile Web3 browsers.
3. **Outreach & Radar (`radar/`):**
   - Never add automated PR or Issue spam scripts. All builder outreach is strictly opt-in and 1-on-1.
