---
paths:
  - "*.lua"
  - "*.sh"
  - "*.cmd"
  - "lua/**"
  - "scripts/**"
  - "vscode_neovim/**"
  - "ideavimrc/**"
  - "lazy-lock.json"
  - ".agent/**"
---

<!-- generated-from: .agent/rules/architecture.md -->

# 架构规则

- 三入口：根 `install.sh` / `install.cmd` 装终端 nvim；`vscode_neovim/install.sh` 装 Cursor / VS Code；`ideavimrc/install.sh` 装 IdeaVim。
- 终端启动链：`init.lua` → `basic` → `keybindings` → `window_control` → `config.lazy` → `lua/plugins/*.lua`。
- 选项真源是 `lua/basic.lua`。vscode-neovim 先 `require("basic")` 再覆盖嵌入层。IdeaVim 手工翻译 `.ideavimrc`。
- LSP 键位有两份：终端 `lsp_server_nvim-lspconfig.lua` 与 vscode 嵌入文件，改一处须核对另一处。
- 依赖清单真源是 `scripts/deps/manifest.sh`。
- 项目 rules / memory / skills 真源是 `.agent/`。`AGENTS.md` 是短入口。`install.sh` 只刷新短入口与指针，不再把决策全文灌进 `AGENTS.md`。
- 专题 Cursor 规则留在 `.cursor/rules/`。`.agent/rules/` 的投影文件不要手改。
- 决策与例外见 `.agent/memory/decisions.md`。

