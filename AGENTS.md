# Neovim Config

基于 Lua 的 Neovim 配置。独立 Git 仓库，支持 macOS、Linux、Windows 与 WSL。

项目真源是 [`.agent/`](.agent/)。开始读 `.agent/memory/project.md`、`.agent/memory/decisions.md` 和 `.agent/rules/security.md`。按本仓目标路径选读 `.agent/rules/` 中匹配 `paths` 的规则，无范围的规则常驻。改配置、插件或脚本前同时读编码与测试要求，已加载的正文不重复读。其余记忆按需读。

## 入口

```bash
./install.sh
bash scripts/headless_validate.sh
```

- 选项真源：`lua/basic.lua`
- 依赖清单：`scripts/deps/manifest.sh`
- 排障：[`TROUBLE_SHOOT.md`](TROUBLE_SHOOT.md)
- 专题规则：`.cursor/rules/headless-testing.mdc`、`.cursor/rules/cross-os-wsl-compat.mdc`

## Agent 行为

1. 与用户交互使用中文。向用户演示 Vim 操作时先换成本配置键位。
2. 决策只写 `.agent/memory/decisions.md`。
3. 改完决策后不必再把全文同步进本文件。
