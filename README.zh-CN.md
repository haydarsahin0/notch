<div align="center">

<a href="https://notchprotocol.org">
  <img src="web/hero-banner.png" alt="NOTCH ($NTCH) — 面向早期独立 GitHub 开发者的链上致敬协议" width="100%" />
</a>

<br/>

[English](README.md) · [Türkçe](README.tr.md) · **简体中文**

<br/>

[![NOTCH 实时徽章](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?theme=dark&v=2)](https://notchprotocol.org/#passport)

[![Contracts CI](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml/badge.svg)](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml)
[![Deploy GitHub Pages](https://github.com/haydarsahin0/notch/actions/workflows/pages.yml/badge.svg)](https://github.com/haydarsahin0/notch/actions/workflows/pages.yml)
[![Solidity 0.8.24](https://img.shields.io/badge/Solidity-0.8.24-191512?style=flat-square)](contracts/foundry.toml)
[![Network: Base](https://img.shields.io/badge/%E7%BD%91%E7%BB%9C-Base%20%E4%B8%BB%E7%BD%91%20(8453)-0052FF?style=flat-square)](https://base.org)
[![License: MIT](https://img.shields.io/badge/%E5%BC%80%E6%BA%90%E5%8D%8F%E8%AE%AE-MIT-B3261E?style=flat-square)](LICENSE)

[**🌐 notchprotocol.org**](https://notchprotocol.org) · [**领取你的 5–100 ★ `$NTCH`**](https://notchprotocol.org/#passport) · [**在 Uniswap 交易 `$NTCH`**](https://app.uniswap.org/swap?chain=base&inputCurrency=ETH&outputCurrency=0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**DexScreener**](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**GeckoTerminal**](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee)

</div>

---

## 为什么做 NOTCH？

绝大多数开源资助和加密激励，只会在项目突破 5,000 Stars 或拿到风投之后才注意到它。**NOTCH (`$NTCH`)** 恰恰相反，它专为最早期阶段而生——致敬那些只有 **5 到 100 颗星**、却在认真打磨实用工具的独立开发者。

- **规则极简：** 符合条件的原创开源仓库可按星标数 **1 颗星 = 1 `$NTCH`**（`5–100 $NTCH`）一次性领取，并获得一枚可嵌入 `README.md` 的实时 **NOTCH SVG 徽章**。
- **拒绝 PR 骚扰：** 我们绝不向开发者仓库自动提交垃圾 Pull Request。开发者可在 [notchprotocol.org](https://notchprotocol.org/#passport) 自愿通过 GitHub OAuth 验证归属，直接从 Base 链上锁定金库领取。
- **零黑箱：** 所有金库、48 小时时间锁、线性归属（Vesting）与 15% 手续费永久销毁机制均由开源 Solidity (`0.8.24`) + OpenZeppelin v5 编写，每次提交均通过 Foundry CI 自动验证。

---

## 协议架构与代币流向

```mermaid
flowchart LR
    MINT["NotchToken.sol\n10,000,000 $NTCH\n(固定总量 · 不可增发 · 零交易税)"]

    MINT -->|"30% · 3,000,000"| GIFT["BuilderGiftVault.sol\n5–100★ 独立仓库 (1★ = 1 NTCH)\n每日上限 5k · 禁止创始人自提"]
    MINT -->|"5% · 500,000"| LP0["创世 Uniswap 流动池\n1% 费率档位 (Base 主网)"]
    MINT -->|"5% · 500,000"| DEV["开发 / 运营钱包\n早期建设份额"]
    MINT -->|"50% · 5,000,000"| LPV["LiquidityTrancheVault.sol\n10 × 500k 分批释放\n30 天冷却期 + 48 小时公开时间锁"]
    MINT -->|"10% · 1,000,000"| VEST["FounderVesting.sol\n12 个月线性归属"]

    GIFT -->|"5–100 $NTCH"| BUILDERS["早期独立 GitHub 开发者\n+ 实时 README SVG 徽章"]
    LPV -->|"提前 48 小时链上公告\n仅限白名单 LP 地址"| LP0
    LP0 -->|"1% 交易手续费"| SPLIT["NotchFeeSplitter.sol\n任何人可无许可触发分配"]
    SPLIT -->|"15% 永久销毁"| BURN["0x000...000\n通缩销毁"]
    SPLIT -->|"85% 协议运维"| FEE["协议手续费接收地址"]
```

---

## 代币经济学（`10,000,000` 固定初始总量）

| 分配项 | 数量 | 占比 | 智能合约 | 链上硬性约束 |
|---|---:|---:|---|---|
| **开发者赠礼金库** | `3,000,000 NTCH` | 30% | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol) | 严格限制 `5–100 ★`，每仓库仅领一次，每日上限 `5,000 NTCH`，合约级禁止创始人/验证者自提 |
| **分批流动性金库** | `5,000,000 NTCH` | 50% | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) | 单批上限 `500,000 NTCH`，`30 天` 冷却期，强制 `48 小时` 公开时间锁，仅可转入白名单 LP |
| **创始人线性归属** | `1,000,000 NTCH` | 10% | [`FounderVesting.sol`](contracts/src/FounderVesting.sol) | 基于审计版 OpenZeppelin `VestingWallet`，365 天线性解锁 |
| **创世流动性** | `500,000 NTCH` | 5% | Uniswap（`1%` 费率） | Base 主网初始 ETH/NTCH 活跃流动性 |
| **开发 / 运营储备** | `500,000 NTCH` | 5% | 部署者地址 | 早期开发与基础设施运营 |

---

## 别听口号，直接看代码（安全证明）

所有反跑路与公平性承诺全部写死在 Solidity 合约中，而非停留在文档里：

| 安全承诺 | 代码级证明 |
|---|---|
| **无隐藏增发** | [`NotchToken.sol`](contracts/src/NotchToken.sol) 仅在构造函数中一次性铸造 `10_000_000 ether`，合约内不存在任何 `mint()` 函数。 |
| **零转账税 / 兼容 Uniswap v3 & v4** | 纯净 OpenZeppelin `ERC20` + `ERC20Permit` + `ERC20Burnable`，无自定义转账钩子、无黑名单、无貔貅逻辑。 |
| **创始人无法掏空 300 万开发者金库** | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol) 检测到 `recipient == owner()` 或 `verifier` 时直接触发 `SelfTransferForbidden()` 回滚，并强制执行 `5 <= stars <= 100` 与每日 `5,000 NTCH` 流出上限。 |
| **无突袭式砸盘加池** | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) 在每次释放前强制要求 `30 天` 冷却、`500k` 上限以及 `48 小时` 公开 `TrancheQueued` 时间锁。 |
| **可验证的 15% 永久销毁** | [`NotchFeeSplitter.sol`](contracts/src/NotchFeeSplitter.sol) 允许*任何人*调用 `distributeNtch()`，通过 `burn()` 永久销毁 `15%`（`1500 bps`），其余 `85%` 转入 `feeRecipient`。 |
| **每次提交自动跑安全测试** | [`NotchProtocol.t.sol`](contracts/test/NotchProtocol.t.sol) 通过 [Contracts CI](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml) 使用 Foundry + OpenZeppelin v5.1.0 自动运行。 |

---

## Base 主网合约清单

> 已部署并验证于 **Base Mainnet (`Chain ID: 8453`)**，区块高度 **`#63502522`**。

| 合约名称 | Base 主网地址 (`Chain ID: 8453`) | 区块浏览器 |
|---|---|---|
| **NotchToken (`$NTCH`)** | `0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b` | [BaseScan](https://basescan.org/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [Blockscout](https://base.blockscout.com/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) |
| **BuilderGiftVault (`3,000,000 NTCH`)** | `0xa9af4c22e4ecdf6caee7be61aabd250c9d956314` | [BaseScan](https://basescan.org/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) · [Blockscout](https://base.blockscout.com/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) |
| **LiquidityTrancheVault (`5,000,000 NTCH`)** | `0x174499bc48828c84e22d4f04d58f592d5f09c772` | [BaseScan](https://basescan.org/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) · [Blockscout](https://base.blockscout.com/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) |
| **FounderVesting (`1,000,000 NTCH`)** | `0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb` | [BaseScan](https://basescan.org/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) · [Blockscout](https://base.blockscout.com/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) |
| **NotchFeeSplitter (`15% 销毁 / 85% 运维`)** | `0xb3a193f72a7676224871627db081e569b8cd1534` | [BaseScan](https://basescan.org/address/0xb3a193f72a7676224871627db081e569b8cd1534) · [Blockscout](https://base.blockscout.com/address/0xb3a193f72a7676224871627db081e569b8cd1534) |
| **NotchGenesisFactory** | `0x24f7ecb835b8ef053ae8875555f49dc5682c877a` | [BaseScan](https://basescan.org/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) · [Blockscout](https://base.blockscout.com/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) |
| **Uniswap v3 创世池 (`ETH/NTCH · 1%`)** | `0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee` (`LP #6699964`) | [Uniswap LP](https://app.uniswap.org/positions/v3/base/6699964) · [DexScreener](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [GeckoTerminal](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee) |

---

## 仓库目录一览

1. **官网、代币经济与 GitHub OAuth 领取入口** ([`web/index.html`](web/index.html) → [访问官网](https://notchprotocol.org/))
   - 协议宣言、1000 万固定总量账本、Solidity 安全证明、Base 主网实时金库余额、一键添加代币以及 GitHub OAuth 一次性自助领取 `$NTCH`。
2. **可审计 Solidity 合约与 Foundry 测试套件** ([`contracts/src/`](contracts/src/))
   - 包含全部 5 个核心协议合约与 [`NotchGenesisFactory.sol`](contracts/src/NotchGenesisFactory.sol)，每次提交均通过 OpenZeppelin v5.1.0 + GitHub Actions 自动测试。
3. **实时 SVG 徽章与 EIP-712 验证 Worker** ([`api/voucher-worker.mjs`](api/voucher-worker.mjs))
   - 部署在零成本 Cloudflare Worker 上，负责验证 GitHub 仓库归属、账号最高星标 `< 1,000 ★`、链上一次性状态、Base 主网 `eth_call` 预演以及动态 SVG 徽章渲染。
4. **零成本 `5–100 ★` 独立开发者雷达** ([`radar/hunt_mini_repos.py`](radar/hunt_mini_repos.py))
   - 基于 `gh api` 发掘活跃的原创（非 Fork）5–100 星独立项目，用于克制的一对一沟通。

---

## 本地开发与验证

```bash
# 1. 编译并运行完整 Foundry 智能合约测试
cd contracts
forge install foundry-rs/forge-std OpenZeppelin/openzeppelin-contracts@v5.1.0 --no-git
forge test -vvv

# 2. 运行零成本 5–100 星独立开发者雷达
cd ..
python3 radar/hunt_mini_repos.py --min-stars 5 --max-stars 100 --limit 15

# 3. 部署免费 Cloudflare Worker 验证服务与实时 SVG 徽章 API
cd api
npm install
wrangler deploy
```

---

## 实时 README SVG 徽章

每个获颁 NOTCH 的仓库都会获得由 `api.notchprotocol.org` 实时托管的官方 NOTCH 标志徽章（支持 `?theme=light` 与 `?theme=dark` 两种主题）：

| 主题 | 实时预览 | Markdown 引用 |
|---|---|---|
| **档案纸（浅色）** | [![NOTCH Light](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=light&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/OWNER/REPO.svg?stars=38)](https://notchprotocol.org)`` |
| **黑曜石（深色）** | [![NOTCH Dark](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=dark&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/OWNER/REPO.svg?stars=38&theme=dark)](https://notchprotocol.org)`` |

---

## 路线图与社区共建

NOTCH 坚持完全公开、与社区共同演进。欢迎查看 [`good first issue`](https://github.com/haydarsahin0/notch/labels/good%20first%20issue) 参与共建，或[立即连接 GitHub 领取你的 5–100 ★ `$NTCH`](https://notchprotocol.org/#passport)。

- [x] 10,000,000 固定总量 `$NTCH` ERC-20 及 5 个金库合约在 Base 主网（`区块 #63502522`）部署并验证
- [x] Uniswap v3 全区间 `1%` 流动性池（`LP #6699964`）上线 + `notchprotocol.org` HTTPS 启用
- [x] GitHub OAuth + EIP-712 一次性自助领取服务（`api.notchprotocol.org`）与深/浅色 README SVG 徽章上线
- [ ] 完成首批 50 位独立开发者（`5–100 ★`，作者最高仓库 `< 1,000 ★`）链上授勋与徽章接入
- [ ] 由社区触发首次 `NotchFeeSplitter` 15% 永久链上销毁事件

## 安全与贡献

- 发现漏洞或合约安全隐患？请查阅 [SECURITY.zh-CN.md](SECURITY.zh-CN.md)。
- 想一起改进智能合约、徽章引擎或开发者雷达？欢迎阅读 [CONTRIBUTING.zh-CN.md](CONTRIBUTING.zh-CN.md) 并认领 Issue。

## Star 增长曲线

<a href="https://star-history.com/#haydarsahin0/notch&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=haydarsahin0/notch&type=Date&theme=dark" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=haydarsahin0/notch&type=Date" />
   <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=haydarsahin0/notch&type=Date" />
 </picture>
</a>

## 开源协议

本项目基于 [MIT License](LICENSE) 开源发布。
