[English](SECURITY.md) · [Türkçe](SECURITY.tr.md) · **简体中文**

# 安全政策

## 适用范围

[`contracts/src/`](contracts/src/) 目录下的全部智能合约均完全开源、部署后不可篡改，并基于经过审计的 OpenZeppelin Contracts v5.1.0 构建：

- `NotchToken.sol` — 固定总量 1000 万 ERC-20（`ERC20`、`ERC20Permit`、`ERC20Burnable`），不可增发、零转账税。
- `BuilderGiftVault.sol` — `Ownable2Step`、`Pausable`、`ReentrancyGuard`、EIP-712 签名验证、每日上限与创始人/验证者自提防护。
- `LiquidityTrancheVault.sol` — `Ownable2Step`、`ReentrancyGuard`、30 天冷却期与强制 48 小时公开时间锁。
- `NotchFeeSplitter.sol` — `Ownable2Step`、`ReentrancyGuard`，无许可触发 15% 永久销毁 / 85% 协议手续费分配。
- `FounderVesting.sol` — OpenZeppelin `VestingWallet`（365 天线性解锁）。

## 漏洞上报方式

对于尚未修复的安全漏洞，请**切勿**在公开的 GitHub Issue 中披露。
请通过本仓库的 GitHub 私密漏洞报告入口（Private Vulnerability Reporting）提交，或直接联系 `@haydarsahin0`，并附上以下信息：

- 受影响的合约与具体函数
- 可复现该问题的最小化 Foundry 概念验证测试（PoC）
- 建议的修复或缓解方案
