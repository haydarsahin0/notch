[English](CONTRIBUTING.md) · [Türkçe](CONTRIBUTING.tr.md) · **简体中文**

# NOTCH (`$NTCH`) 贡献指南

欢迎为智能合约、Base RPC 追踪面板、实时 README SVG 徽章服务以及独立开发者雷达贡献代码或建议。

## 贡献规范

1. **智能合约 (`contracts/src/`)：**
   - 保持 `NotchToken.sol` 严格零转账税、无黑名单、无部署后增发函数。
   - 针对每一项状态变更或异常回滚条件，在 `contracts/test/NotchProtocol.t.sol` 中补充 Foundry 单元测试。
   - 提交 Pull Request 前请先运行 `forge test -vvv` 确保全部测试通过。
2. **前端页面 (`web/`)：**
   - 保持 `web/index.html` 和 `web/panel.html` 为零构建依赖的纯静态文件，完整兼容 GitHub Pages 与移动端 Web3 钱包浏览器。
3. **开发者雷达与社区联络 (`radar/`)：**
   - 严禁加入任何自动批量发 PR 或 Issue 的垃圾脚本。所有开发者沟通必须坚持克制、自愿、一对一原则。
