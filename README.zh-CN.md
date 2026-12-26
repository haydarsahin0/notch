<div align="center">

<a href="https://notchprotocol.org">
  <img src="web/hero-banner.png" alt="NOTCH ($NTCH) — 面向早期 GitHub 独立开发者的 Base 链上认可协议" width="100%" />
</a>

<br/>

[English](README.md) · [Türkçe](README.tr.md) · **简体中文**

<br/>

[![NOTCH 实时徽章](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?theme=dark&v=2)](https://notchprotocol.org/#passport)

[![Contracts CI](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml/badge.svg)](https://github.com/haydarsahin0/notch/actions/workflows/ci.yml)
[![Deploy GitHub Pages](https://github.com/haydarsahin0/notch/actions/workflows/pages.yml/badge.svg)](https://github.com/haydarsahin0/notch/actions/workflows/pages.yml)
[![Solidity 0.8.24](https://img.shields.io/badge/Solidity-0.8.24-191512?style=flat-square)](contracts/foundry.toml)
[![Network: Base](https://img.shields.io/badge/Network-Base%20Mainnet%20(8453)-0052FF?style=flat-square)](https://base.org)
[![License: MIT](https://img.shields.io/badge/License-MIT-B3261E?style=flat-square)](LICENSE)

[**🌐 notchprotocol.org**](https://notchprotocol.org) · [**领取 5–100 ★ `$NTCH`**](https://notchprotocol.org/#passport) · [**Uniswap v3 交易**](https://app.uniswap.org/swap?chain=base&inputCurrency=ETH&outputCurrency=0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**DexScreener**](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [**GeckoTerminal**](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee)

</div>

> [!TIP]
> **你的原创公开仓库正处于 5–100 星阶段吗？** 访问 [**notchprotocol.org/#passport**](https://notchprotocol.org/#passport)，20 秒完成 GitHub OAuth 验证即可在 Base 主网免费领取 **`1 Star = 1 $NTCH`** 及实时 README SVG 徽章。无 PR 垃圾信息，无 VC 门槛。

---

## 实时产品展示

<table>
  <tr>
    <td width="50%" align="center">
      <a href="https://notchprotocol.org">
        <img src="web/preview-dapp.png" alt="NOTCH v2.2 风暴云层、实时降雨与上升水面首页" width="100%" />
      </a>
      <sub><b>实时降雨与上升水面首页 (v2.2)</b> · Satoshi 字体与实时 Base RPC</sub>
    </td>
    <td width="50%" align="center">
      <a href="https://notchprotocol.org/#manifesto">
        <img src="web/preview-manifesto.png" alt="NOTCH 滚动变形白色悬浮导航与 3D 翻转档案卡" width="100%" />
      </a>
      <sub><b>滚动悬浮胶囊导航与 3D 翻转卡</b> · 实时进度星图与链上规格</sub>
    </td>
  </tr>
  <tr>
    <td width="50%" align="center">
      <a href="https://notchprotocol.org">
        <img src="web/preview-wallet.png" alt="原生 EIP-6963 Base 钱包连接" width="100%" />
      </a>
      <sub><b>EIP-6963 Base 钱包</b> · 自动切换 Base 与徽标余额</sub>
    </td>
    <td width="50%" align="center">
      <a href="https://notchprotocol.org">
        <img src="web/preview-swap.png" alt="站内 Uniswap v3 ETH 兑换 NTCH" width="100%" />
      </a>
      <sub><b>站内 Uniswap v3 兑换</b> · 丝滑滚动报价与单笔购买</sub>
    </td>
  </tr>
</table>

---

## 快速导航

<table>
  <tr>
    <td width="50%" valign="top">
      <sub>01 / 智能合约</sub>
      <h3><a href="contracts/src/">可审计 Solidity 金库合约</a></h3>
      <p>5 个 OpenZeppelin v5 核心合约 + <code>NotchGenesisFactory</code>。固定 1000 万总量、0% 转账税、90% 链上锁定、15% 永久手续费销毁，每次提交自动运行 Foundry CI 测试。</p>
      <p><a href="contracts/src/"><b>查看 Solidity 合约 →</b></a></p>
    </td>
    <td width="50%" valign="top">
      <sub>02 / 实时 DAPP、卡片工作室与销毁</sub>
      <h3><a href="https://notchprotocol.org">notchprotocol.org</a></h3>
      <p>零依赖 Apple Liquid Glass 网页应用：内置<strong>免登录 2K 开发者护照卡片生成器</strong>、EIP-6963 Base 钱包、站内 Uniswap v3 兑换、<strong>无许可 15% 销毁控制台</strong>与支持 0% 税率 <code>$NTCH</code> 打赏的<strong>独立开发者名录</strong>。</p>
      <p><a href="https://notchprotocol.org/#card-studio"><b>生成你的护照卡片 →</b></a></p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <sub>03 / 验证器与徽章 API</sub>
      <h3><a href="api/voucher-worker.mjs">实时 SVG 徽章与 EIP-712 Worker</a></h3>
      <p>运行于 <code>api.notchprotocol.org</code> 的免费 Cloudflare Worker，负责 GitHub 所有权核验、Base 主网 <code>eth_call</code> 预演模拟与动态 SVG 徽章渲染。</p>
      <p><a href="api/voucher-worker.mjs"><b>查看 Worker 源码 →</b></a></p>
    </td>
    <td width="50%" valign="top">
      <sub>04 / 开源增长与开发者雷达</sub>
      <h3><a href="https://github.com/haydarsahin0/notch-x-algorithm">NOTCH X 算法增长引擎</a></h3>
      <p>配套 MIT 开源仓库，包含 0 成本 GitHub → X <code>5–100 ★</code> 开发者发现工具、反 AI 模板语言检查器及驱动 <code>@haydarvibe</code> 的闭环实验记忆库。</p>
      <p><a href="https://github.com/haydarsahin0/notch-x-algorithm"><b>探索增长引擎 →</b></a></p>
    </td>
  </tr>
</table>

---

## 架构与代币流向

<p align="center">
  <img src="web/launch-flowchart.png" alt="NOTCH ($NTCH) 链上架构、锁定金库与 15% 永久销毁流程" width="100%" />
</p>

<details>
<summary><b>查看 Mermaid 架构源码</b></summary>

```mermaid
flowchart LR
    MINT["NotchToken.sol\n10,000,000 $NTCH\n(固定总量 · 不可增发 · 0% 税)"]

    MINT -->|"30% · 3,000,000"| GIFT["BuilderGiftVault.sol\n5–100★ 仓库 (1★ = 1 NTCH)\n日上限 5k · 禁止创始人提取"]
    MINT -->|"5% · 500,000"| LP0["创世 Uniswap 池\n1% 费率层 (Base 主网)"]
    MINT -->|"5% · 500,000"| DEV["开发 / 运营钱包\n初始开发者份额"]
    MINT -->|"50% · 5,000,000"| LPV["LiquidityTrancheVault.sol\n10 × 500k 分批释放\n30 天冷却 + 48 小时时间锁"]
    MINT -->|"10% · 1,000,000"| VEST["FounderVesting.sol\n12 个月线性解锁"]

    GIFT -->|"5–100 $NTCH"| BUILDERS["独立 GitHub 开发者\n+ 实时 README SVG 徽章"]
    LPV -->|"48 小时公开公示\n仅限 LP 目标地址"| LP0
    LP0 -->|"1% 交易手续费"| SPLIT["NotchFeeSplitter.sol\n无许可分账合约"]
    SPLIT -->|"15% 永久销毁"| BURN["0x000...000\n通缩总供应"]
    SPLIT -->|"85% 协议收入"| FEE["协议费用钱包"]
```

</details>

---

## 代币经济学（`10,000,000` 固定初始总量）

| 分配项 | 数量 | 占比 | 智能合约 | 链上强制规则 |
|---|---:|---:|---|---|
| **开发者赠予金库** | `3,000,000 NTCH` | 30% | [`BuilderGiftVault.sol`](contracts/src/BuilderGiftVault.sol) | `5–100 ★` 区间、单仓库限领 1 次、每日 `5,000 NTCH` 上限、禁止创始人自提 |
| **分批流动性金库** | `5,000,000 NTCH` | 50% | [`LiquidityTrancheVault.sol`](contracts/src/LiquidityTrancheVault.sol) | 单批上限 `500,000 NTCH`、`30 天`冷却、`48 小时`公开时间锁、仅限白名单 LP |
| **创始人线性解锁** | `1,000,000 NTCH` | 10% | [`FounderVesting.sol`](contracts/src/FounderVesting.sol) | 经审计的 OpenZeppelin `VestingWallet`，365 天线性释放 |
| **创世流动性** | `500,000 NTCH` | 5% | Uniswap v3 (`1%` 全区间) | Base 主网活跃 ETH/NTCH 池 (`LP #6699964`) |
| **开发 / 运营储备** | `500,000 NTCH` | 5% | 部署者钱包 | 早期开发者赠礼与运营储备 |

---

## Base 主网合约注册表（`Chain ID: 8453` · 区块 `#63502522`）

| 合约 | Base 主网地址 | 浏览器 |
|---|---|---|
| **NotchToken (`$NTCH`)** | `0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b` | [BaseScan](https://basescan.org/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [Blockscout](https://base.blockscout.com/token/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) |
| **BuilderGiftVault (`3M`)** | `0xa9af4c22e4ecdf6caee7be61aabd250c9d956314` | [BaseScan](https://basescan.org/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) · [Blockscout](https://base.blockscout.com/address/0xa9af4c22e4ecdf6caee7be61aabd250c9d956314) |
| **LiquidityTrancheVault (`5M`)** | `0x174499bc48828c84e22d4f04d58f592d5f09c772` | [BaseScan](https://basescan.org/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) · [Blockscout](https://base.blockscout.com/address/0x174499bc48828c84e22d4f04d58f592d5f09c772) |
| **FounderVesting (`1M`)** | `0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb` | [BaseScan](https://basescan.org/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) · [Blockscout](https://base.blockscout.com/address/0xe8c6bb02d027d243ce6fcad23052b8ab3745f7cb) |
| **NotchFeeSplitter (`15% 销毁`)** | `0xb3a193f72a7676224871627db081e569b8cd1534` | [BaseScan](https://basescan.org/address/0xb3a193f72a7676224871627db081e569b8cd1534) · [Blockscout](https://base.blockscout.com/address/0xb3a193f72a7676224871627db081e569b8cd1534) |
| **NotchGenesisFactory** | `0x24f7ecb835b8ef053ae8875555f49dc5682c877a` | [BaseScan](https://basescan.org/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) · [Blockscout](https://base.blockscout.com/address/0x24f7ecb835b8ef053ae8875555f49dc5682c877a) |
| **Uniswap v3 创世池 (`1%`)** | `0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee` (`LP #6699964`) | [Uniswap](https://app.uniswap.org/positions/v3/base/6699964) · [DexScreener](https://dexscreener.com/base/0xa0e8cb2b9277a1514b4276f5e742fc5a3d41259b) · [GeckoTerminal](https://www.geckoterminal.com/base/pools/0xb50dd48a14fcacb00cadb5afb1d16bf68ff7e5ee) |

---

## 实时 README SVG 徽章

| 主题 | 实时预览 | Markdown 代码 |
|---|---|---|
| **浅色档案纸 (Light)** | [![NOTCH Light](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=light&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/OWNER/REPO.svg?stars=38)](https://notchprotocol.org)`` |
| **深色黑曜石 (Dark)** | [![NOTCH Dark](https://api.notchprotocol.org/badge/haydarsahin0/notch.svg?stars=38&theme=dark&v=2)](https://notchprotocol.org/#passport) | ``[![Notched](https://api.notchprotocol.org/badge/OWNER/REPO.svg?stars=38&theme=dark)](https://notchprotocol.org)`` |

如需让徽章跟随读者的配色偏好，请替换以下三个网址中的 `OWNER` 和 `REPO`。省略 `stars` 参数时，徽章会显示当前的星标数。备用图片使用默认的浅色主题。

```html
<a href="https://notchprotocol.org/#passport">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.notchprotocol.org/badge/OWNER/REPO.svg?theme=dark">
    <source media="(prefers-color-scheme: light)" srcset="https://api.notchprotocol.org/badge/OWNER/REPO.svg?theme=light">
    <img src="https://api.notchprotocol.org/badge/OWNER/REPO.svg" alt="此仓库的 NOTCH 徽章">
  </picture>
</a>
```

---

<details>
<summary><b>本地开发、Foundry 合约测试与 Worker 部署命令</b></summary>

```bash
cd contracts
forge install foundry-rs/forge-std OpenZeppelin/openzeppelin-contracts@v5.1.0 --no-git
forge test -vvv

cd ../api
npm install
wrangler deploy
```

</details>

---

## 路线图与社区贡献

欢迎查看 [`good first issue`](https://github.com/haydarsahin0/notch/labels/good%20first%20issue)、[CONTRIBUTING.zh-CN.md](CONTRIBUTING.zh-CN.md) 与 [SECURITY.zh-CN.md](SECURITY.zh-CN.md)。

- [x] 固定 `10,000,000 $NTCH` ERC-20 与 5 个 Solidity 金库合约在 Base 主网（`区块 #63502522`）部署并验证
- [x] Uniswap v3 全区间 `1%` 流动性池（`LP #6699964`）上线 + `notchprotocol.org` HTTPS 启用
- [x] 实时 GitHub OAuth EIP-712 领取服务（`api.notchprotocol.org`）+ 纯标志 README SVG 徽章
- [x] Apple Liquid Glass 界面重塑 + 原生 EIP-6963 Base 钱包连接（`v1.1.0`）
- [x] 开源 0 成本 X 开发者发现与增长引擎（[`haydarsahin0/notch-x-algorithm`](https://github.com/haydarsahin0/notch-x-algorithm)）
- [ ] 首批 50 位独立 GitHub 开发者（`5–100 ★`）链上领取与徽章接入
- [ ] 社区触发首次 `NotchFeeSplitter` 15% 链上永久销毁事件

## Star History

<a href="https://star-history.com/#haydarsahin0/notch&Date">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="web/star-history-dark.svg" />
   <source media="(prefers-color-scheme: light)" srcset="web/star-history-light.svg" />
   <img alt="haydarsahin0/notch Star History Chart — 5 Stars" src="web/star-history-dark.svg" width="100%" />
 </picture>
</a>

---

<p align="center">
  <b>构建 · 验证 · 发布于 Base。</b><br/>
  <sub>基于 <a href="LICENSE">MIT 协议</a> 开源发布。</sub>
</p>
