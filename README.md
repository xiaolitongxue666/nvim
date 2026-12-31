# Neovim Configuration

基于 Lua 的 Neovim 配置，使用 [lazy.nvim](https://github.com/folke/lazy.nvim) 管理插件。独立 Git 仓库，支持 macOS、Linux、Windows（Win10 与 Win11）、WSL。各环境的 `$HOME`、fnm、uv 互不共用；WSL 不使用 `/mnt/c` 上的 node 或 uv。Windows 安装走 Git Bash。

**要求**：Neovim **0.11.0+**、Git、当前环境的 Node 24 且 `>=24.9`。所有平台安装和无头验收都只执行 `fnm use default` 选择版本。工具最低要求是 `>=24.9`，但默认版必须是 24.x；不符合时在当前环境重跑 script_tool 的 `deploy.sh`。WSL 会先检查可执行路径，再检查 npm 全局 prefix 和 root；允许 WSLg 的本机 fnm multishell。

`./install.sh` 安装 [uv](https://github.com/astral-sh/uv)、[fnm](https://github.com/Schniz/fnm)（macOS 走官方安装器，不走 Homebrew）、Neovim、rustup，以及 Python venv（仅 pynvim）和 npm 全局包（`neovim`、`tree-sitter-cli`，跟当前 fnm Node 的 prefix）。每次仍升级 Python 包，并用目标 venv 的解释器验证 `import pynvim`；升级或导入失败会停止安装。装完后再跑 agent-config 的 `scripts/install-tools.sh`。LSP、格式化与调试由 Neovim 内 Mason 安装。缺失的 `fd`、`ripgrep` 会补装。不再安装 Go、Ruby、Composer 或 Homebrew llvm。

## 安装与更新

```bash
git clone <本仓库地址> ~/.config/nvim
cd ~/.config/nvim
chmod +x install.sh
./install.sh
```

更新：`git pull && ./install.sh`（Windows 也可双击或运行根目录 `install.cmd`）

**环境变量（可选）**：

| 变量 | 默认 | 说明 |
|------|------|------|
| `INSTALL_TIMING` | `0` | `1` 时向 stderr 输出依赖与无头各阶段的 `stage`、`seconds`、`result`，不记录命令参数 |
| `USE_PROXY` | `1` | 外网走 `127.0.0.1:7890`（WSL 用宿主机 IP）；`0` 关闭 |
| `NVIM_SKIP_MASON` | `1` | `0` 时在 install 中 headless 预装 Mason（慢）；默认跳过，首次 `nvim` 自动安装 |
| `NVIM_MASON_TIMEOUT` | `120` | Mason 同步超时（秒） |
| `NVIM_SKIP_HEADLESS` | 未设 | `1` 跳过末尾无头验收 |
| `NVIM_SKIP_LAZY_UPDATE` | `1` | `0` 时执行 `Lazy! update`，等待当前 Mason 任务完成，有界等待超时则验收失败 |
| `NVIM_LAZY_WAIT_MS` | `90000` | 全量模式下 Lazy 返回后的等待上限（1–90000 毫秒），就绪即结束；同步进程整体超时 180 秒 |

无头验收：`./scripts/headless_validate.sh`（`install.sh` 末尾默认调用；`NVIM_SKIP_HEADLESS=1` 可跳过）

查看当前配置目录：`:echo stdpath('config')`（优先 `$XDG_CONFIG_HOME/nvim` 或 `~/.config/nvim`）。

Windows / `%APPDATA%` / Mason 等问题见 [TROUBLE_SHOOT.md](TROUBLE_SHOOT.md)。

## 跨编辑器统一配置（可选）

与终端 Neovim 共享编辑习惯时，可在 Cursor/VS Code 或 IntelliJ 系列 IDE 中部署子目录配置（与主 `init.lua`、Lazy 插件**相互独立**）。

| 运行时 | 配置入口 | 安装 |
|--------|----------|------|
| 终端 `nvim` | [init.lua](init.lua) + `lua/plugins/` | `./install.sh` 或根目录 `install.cmd` |
| Cursor / VS Code | [vscode_neovim_init.lua](vscode_neovim/vscode_neovim_init.lua) | `cd vscode_neovim && ./install.sh` |
| IntelliJ 系列 | [ideavimrc/.ideavimrc](ideavimrc/.ideavimrc) → `~/.ideavimrc` | `cd ideavimrc && ./install.sh` |

- **选项**：以 [lua/basic.lua](lua/basic.lua) 为单一来源；vscode-neovim 通过 `require("basic")` 加载，仅对嵌入层做少量覆盖；IdeaVim 使用 IdeaVim 支持的 `set` 子集（映射表见子 README）。
- **键位**：与 [lua/keybindings.lua](lua/keybindings.lua) 对齐；vscode 侧用 `VSCodeNotify` 映射编辑器命令，IdeaVim 侧 Neovim 优先、与 IDEA 冲突的键已改前缀。细节见 [vscode_neovim/README.md](vscode_neovim/README.md)、[ideavimrc/README.md](ideavimrc/README.md)。

Windows 可用根目录及各子目录下的 `install.cmd`（调用 Git Bash 执行 `install.sh`）。子安装排错见 [TROUBLE_SHOOT.md](TROUBLE_SHOOT.md#可选vscode-neovim--ideavim-安装排错)。

## 文档导航

| 文档 | 内容 |
|------|------|
| [docs/LSP_VIEW_AND_MANAGE.md](docs/LSP_VIEW_AND_MANAGE.md) | LSP 查看、Mason、键位、排错 |
| [docs/PRACTICAL_VIM.md](docs/PRACTICAL_VIM.md) | Practical Vim 技巧 1–121 与本配置键位对照 |
| [TROUBLE_SHOOT.md](TROUBLE_SHOOT.md) | Windows 路径、install.sh、Mason |
| [docs/INVENTORY.md](docs/INVENTORY.md) | 文件/脚本/插件清单（当前基线） |
| [`.agent/memory/decisions.md`](.agent/memory/decisions.md) | 项目决策记忆；根 `PROJECT_MEMORY.md` 只作指针 |
| [docs/plugin_github_audit.txt](docs/plugin_github_audit.txt) | 当前启用插件的 GitHub 核查原始数据 |
| [ideavimrc/README.md](ideavimrc/README.md) | 可选：IntelliJ IdeaVim |
| [vscode_neovim/README.md](vscode_neovim/README.md) | 可选：Cursor/VS Code + vscode-neovim（`install.sh` 写入本机路径） |

## 项目结构

```
~/.config/nvim/
├── init.lua                 # 入口：basic → keybindings → window_control → lazy
├── install.sh               # 安装/依赖/路径注入（18 步；见 scripts/deps/）
├── install.cmd              # Windows：Git Bash 调用 install.sh
├── lua/
│   ├── basic.lua
│   ├── keybindings.lua
│   ├── window_control.lua
│   ├── config/lazy.lua
│   ├── config/neo_tree_session.lua  # persistence 会话 + neo-tree sidecar
│   └── plugins/             # 36 个插件规格文件
├── scripts/
│   ├── common.sh            # 日志/目录/Windows 环境/代理
│   ├── deps/                # 依赖清单与跨平台安装模块
│   ├── headless_validate.sh # 无头 Lazy + checkhealth 验收
│   ├── tests/test_deps.sh   # 依赖模块单元测试
│   └── bash.cmd             # Windows toggleterm 用 Git Bash（可配置）
├── ideavimrc/               # 可选：IdeaVim（.ideavimrc + install.sh/.cmd）
├── vscode_neovim/           # 可选：vscode-neovim（init + settings 模板 + install）
├── docs/
├── TROUBLE_SHOOT.md
├── PROJECT_MEMORY.md
├── .agent/
└── lazy-lock.json
```

## 启动流程

```mermaid
flowchart TD
    A[启动 Neovim] --> B[init.lua]
    B --> C[basic.lua]
    B --> D[keybindings.lua]
    B --> E[window_control]
    B --> F[config.lazy]
    F --> G[lazy.setup]
    G --> H[plugins/*.lua]
    H --> I[LSP / Treesitter / CMP / UI]
```

## 核心模块

| 模块 | 职责 |
|------|------|
| `basic.lua` | 编码、UI、搜索、剪贴板、provider |
| `keybindings.lua` | Leader、hjkl 重映射、窗口、保存 |
| `window_control.lua` | 插件窗口智能缩放 |
| `config/lazy.lua` | lazy.nvim 引导 |
| `plugins/*.lua` | 按功能拆分的插件配置 |

## 快捷键概要

Leader 为 `<Space>`。光标：`i/k/j/l` 对应上/下/左/右（与 Vim 默认不同）。

| 类别 | 键位 | 说明 |
|------|------|------|
| 文件 | `S` | 保存 |
| 文件 | `<leader>Q` | 保存并退出 |
| 终端 | `<leader>/` | ToggleTerm（cwd=Neovim 工作目录；Win 用 Git Bash） |
| 会话 | starter `s` / `S` | 恢复 cwd 会话 / 优先带 neo-tree sidecar 的最近会话 |
| 树 | `<leader>e` / `<leader>fe` | neo-tree 切换（`execute({ toggle })`；勿 `:q`/`<leader>q` 关侧栏，易 E95） |
| 树 | `<leader>fE` | neo-tree（当前文件所在目录） |
| 大纲 | `<leader>O` | outline |
| Tab | `[b` / `]b` / `<leader>[` / `<leader>]` | 当前分屏内切换 buffer（winbar，见下节） |
| Tab | `<leader>b` | 关闭当前分屏 tab（删 buffer） |
| 窗口 | `<leader>q` | 关闭当前分屏 window（**不**删 buffer / tab） |
| 窗口 | `<leader>wr` | 平衡窗口布局（`wincmd =`，终端 resize 乱了时用） |
| Tab | `<A-h/j/k/l>` | 将 buffer 移到相邻分屏 |
| 终端 | `Ctrl+Up/Down` | 调整当前窗口高度（toggleterm 限高 8～55% 屏高，`window_control.lua`） |
| LSP | `D` | 悬停（LSP buffer；全局 `K` 为下移 5 行） |
| LSP | `<leader>cf` | 格式化（conform，与保存时一致） |
| Mason | `<leader>cm` | Mason |
| 补全 | `Tab` / `Shift-Tab` | cmp（含 snippet 跳转；与 winbar/tab 无关） |
| 补全菜单 | `<C-f>` / `<C-b>` | 滚动文档（插入模式） |

完整列表：`:WhichKey` 或各 `lua/plugins/*.lua` 内 `keys`/`mappings`。

### 分屏 Tab（winbar）

每个编辑器组有自己的 tab 行——Neovim 里对应的是 **winbar**（每个 window 一条顶栏），不是 tabline。

| 组件 | 文件 | 状态 |
|------|------|------|
| [winbuf.nvim](https://github.com/e-sigs/winbuf.nvim) | `lua/plugins/ui_buffer_tabpage_winbuf.lua` | **启用** |
| `showtabline` | `lua/basic.lua` | `0`（关闭全局 tabline 顶栏） |

键位见上表「Tab / 窗口 / 树」行；细节与 PROJECT_MEMORY #24 一致。LSP 与 Mason 详见 [docs/LSP_VIEW_AND_MANAGE.md](docs/LSP_VIEW_AND_MANAGE.md)。

## 插件 GitHub 状态

核查时间：2026-08-01（commits atom feed，原始输出见 [docs/plugin_github_audit.txt](docs/plugin_github_audit.txt)）。

### 当前状态（启用插件）

| 仓库 | 状态 | 建议 |
|------|------|------|
| [folke/snacks.nvim](https://github.com/folke/snacks.nvim) | **主 picker + input**（2026-08-01 起） | 替代 telescope 与 archived 的 dressing；opencode 共用 |
| [echasnovski/mini.comment](https://github.com/echasnovski/mini.comment) | **启用**（2026-08-01 替代 Comment.nvim） | 键位 gcc/gc/gbc 兼容，活跃维护 |
| `mason-org/mason.nvim` / `mason-lspconfig.nvim` | 已切换到上游组织 | 与当前上游一致；安装/更新由 tool-installer 统一 |
| [e-sigs/winbuf.nvim](https://github.com/e-sigs/winbuf.nvim) | **启用**；分屏 winbar tab | 每 window 独立 tab 行；见 README「分屏 Tab」 |
| [akinsho/toggleterm.nvim](https://github.com/akinsho/toggleterm.nvim) | 2025-03 后无提交（17 个月） | 功能正常；长期可评估迁 snacks.terminal |
| [numToStr/Comment.nvim](https://github.com/numToStr/Comment.nvim) | 已移除（2024-06 停更） | 见上 mini.comment |
| [nvim-telescope/telescope.nvim](https://github.com/nvim-telescope/telescope.nvim) | 已移除（2026-08-01） | 见上 snacks.picker |
| [nvim-pack/nvim-spectre](https://github.com/nvim-pack/nvim-spectre) | 2025-05 后较少提交 | 仍可用 |
| [saadparwaiz1/cmp_luasnip](https://github.com/saadparwaiz1/cmp_luasnip) | 2024-11 后较少提交 | 仍可用；关注 cmp/LuaSnip 大版本 |

### 历史归档仓库（已移除或替换）

- `folke/neodev.nvim` → 使用 `folke/lazydev.nvim`
- `nvim-treesitter/nvim-treesitter` → 使用 `neovim-treesitter/nvim-treesitter`
- `stevearc/dressing.nvim` → 使用 `folke/snacks.nvim`（input/picker）
- `nvim-telescope/telescope.nvim` + `telescope-fzf-native.nvim` → 使用 `folke/snacks.nvim`（picker，2026-08-01）
- `numToStr/Comment.nvim` → 使用 `echasnovski/mini.comment`（2026-08-01）
- `akinsho/bufferline.nvim` → 使用 `e-sigs/winbuf.nvim`（2026-08-01 移除死配置）

### 候选（未接入）

记录日期：2026-09-29。下列仓库只作未来评估，未写入 `lua/plugins/` 或 `lazy-lock.json`。

| 仓库 | 状态 | 说明 |
|------|------|------|
| [olimorris/codecompanion.nvim](https://github.com/olimorris/codecompanion.nvim) | **未来候选** | Neovim 内 LLM / Agent 编程助手：Chat、inline 变换、ACP、MCP；适配 Anthropic、OpenAI、Gemini、Copilot 等，也可接 Claude Code、Codex 一类 CLI agent。文档：[codecompanion.olimorris.dev](https://codecompanion.olimorris.dev)。上游示例依赖 `nvim-lua/plenary.nvim` 与 `nvim-treesitter`。接入前与现有 `NickvanDyke/opencode.nvim`（`lua/plugins/code_ai_opencode.lua`）评估重叠。 |

## 配置冲突与治理

以下项已在本次整治中**处理**或**文档化**；机制说明便于后续维护。

| 优先级 | 冲突 | 机制 | 处理 |
|--------|------|------|------|
| **高** | `<Tab>` cmp vs LuaSnip | 两处 `i` 模式 Tab 映射 | LuaSnip 的 `keys` 已移除，由 cmp 统一 |
| **高** | `<C-f>`/`<C-b>` cmp vs noice | 插入模式同键 | noice 滚动限制为 `n`/`s`，cmp 保留 `i` |
| **高** | Python `pyright` + `ruff_lsp` | 双 LSP 诊断 | pyright 关闭 publishDiagnostics，ruff 负责 lint |
| **高** | 保存 conform vs `<leader>cf` LSP format | 不同格式化路径 | `<leader>cf` 改为 `conform.format()` |
| **高** | `<leader>/` 三处定义 | keybindings + toggleterm ×2 | keybindings 与 toggleterm 重复映射已删，仅 lazy `keys` |
| **中** | mason-lspconfig 默认 handler | 空 `{}` 二次 `vim.lsp.enable` | handler 改为 no-op，由 lspconfig 主配置 enable |
| **中** | neo-tree `S` vs 全局保存 `S` | 树内水平分屏占键 | 树内改为 `s` 打开分屏 |
| **中** | neo-tree `document_symbols` + outline | 双符号侧栏 | 已移除 neo-tree 的 `document_symbols`，保留 outline |
| **中** | hardtime 在特殊 UI buffer 抢键 | 侧栏/选择器体验受影响 | 已加入 `neo-tree`/`mason`/`DressingSelect` 白名单；picker 迁移后为 `snacks_picker_input/list` |
| **中** | `<leader>wr` 双义 | window_control 与 LSP on_attach 冲突 | 已删除 window_control 的 `wr`，恢复布局用 `<leader>wb`（2026-08-01） |
| **中** | `wrap` 全局/窗口不一致 | 新窗口意外换行 | 统一 `vim.o.wrap = false`（2026-08-01） |
| **低** | `[b`/`]b` 与 `<leader>[`/`]` | 别名 | 保留，which-key 说明即可 |
| **低** | winbuf + lualine 诊断 | 分屏 tab 与状态栏均可能显示诊断 | 可关 winbuf `diagnostics` 或保留 buffer 内 virtual text |

验证：

```vim
:verbose imap <Tab>
:verbose imap <C-f>
:verbose nmap <leader>/
:lua print(vim.inspect(vim.tbl_map(function(c) return c.name end, vim.lsp.get_clients())))
```

## 维护建议

0. **插件规格文件头注释**（`lua/plugins/*.lua`）统一三行格式，仅改文件头、不改 spec/config 逻辑：

```lua
-- owner/repo
-- 一行中文功能说明
-- https://github.com/owner/repo
```

1. `opencode` 的 `go`/`goo` 可迁移到 `<leader>a…` 前缀，减少与内置 `g` 序列冲突。
2. `vscode_neovim/settings.json` **勿提交本机** `neovimInitVimPaths`；路径由 `vscode_neovim/install.sh` 写入用户 `User/settings.json`；改模板编辑器项后重新运行该安装脚本。
3. 定期执行 `:Lazy update`、`:MasonUpdate`、`:checkhealth`。
4. 改 `basic.lua` / `keybindings.lua` 时同步检查 `vscode_neovim_init.lua` 与 `ideavimrc/.ideavimrc`（子 README 含 `basic.lua` 映射表）。
5. 改终端 LSP 键位（`gd` 等）时同步 [vscode_neovim/vscode_neovim_init.lua](vscode_neovim/vscode_neovim_init.lua) 的 `VSCodeNotify` 映射；嵌入层依赖编辑器语言扩展（如 clangd），见 [vscode_neovim/README.md](vscode_neovim/README.md)。

## 健康检查

```vim
:checkhealth
```

推荐维护顺序（无头，需先 `eval "$(fnm env --use-on-cd)"`）：

```bash
./install.sh
nvim --headless -u init.lua -c "Lazy! update" -c "qa!"
nvim --headless -u init.lua \
  -c "lua vim.wait(25000, function() return pcall(require,'nvim-treesitter.configs') end)" \
  -c "checkhealth" -c "w! docs/nvim_checkhealth_final.log" -c "qa!"
```

细节与排错见 [`.cursor/rules/headless-testing.mdc`](.cursor/rules/headless-testing.mdc)。缺失工具可由 `./install.sh` 安装。

**代理（默认启用）：** `scripts/common.sh` 的 `setup_default_proxy` 在 `install.sh` 与无头验收开头执行——本机 `127.0.0.1:7890`，WSL 自动解析宿主机 IP；2s 探测不可达则跳过，避免 git/npm 挂起。关闭：`env USE_PROXY=0 ./install.sh`；覆盖：`PROXY_HOST` / `PROXY_PORT`。直接启动 `nvim` 时 `basic.lua` 按相同规则设置环境变量（已有 `http_proxy` 或 `NVIM_PROXY_URL` 时不覆盖）。成功时不 `vim.notify`；端口不可达才打 `WARN`。

## 维护

- 插件按 `lua/plugins/<功能>_<插件名>.lua` 命名。
- 改插件后：`:Lazy sync`；改 LSP 工具：`:MasonUpdate`。
- 整治后更新图谱：`graphify update .`（若使用 graphify）。

## 参考链接

- [Neovim 文档](https://neovim.io/doc/user/)
- [lazy.nvim](https://github.com/folke/lazy.nvim)
- [本仓库](https://github.com/xiaolitongxue666/nvim)
