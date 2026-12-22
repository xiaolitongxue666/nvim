# 项目背景

本仓是 Neovim 配置，同时提供 vscode-neovim 与 IdeaVim 入口。仓库即 `~/.config/nvim` 时可就地安装。

- 终端安装：`./install.sh` 或 `install.cmd`
- 无头验收：`bash scripts/headless_validate.sh`
- 当前环境顺序：script_tool `deploy.sh` → 本仓 `./install.sh` → agent-config `scripts/install-tools.sh`
- 项目规则与记忆真源：`.agent/`
- 决策记忆：[`decisions.md`](decisions.md)
