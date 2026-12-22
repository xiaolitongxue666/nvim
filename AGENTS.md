# Neovim Config

基于 Lua 的 Neovim 配置。独立 Git 仓库，支持 macOS、Linux、Windows 与 WSL。

项目布局真源是 [`.agent/`](.agent/)：规则 `.agent/rules/`，记忆 `.agent/memory/`，技能 `.agent/skills/`。会话开始读本文件、`.agent/rules/`、`.agent/memory/project.md`、`.agent/memory/decisions.md`。`progress.md` / `failures.md` / `discoveries.md` 按需读。根 [`PROJECT_MEMORY.md`](PROJECT_MEMORY.md) 只指向决策记忆。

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
