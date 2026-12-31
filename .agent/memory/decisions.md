# Project Memory (Compact)

1) **安装入口与项目规则** — 根 `install.sh` / `install.cmd` 装终端 nvim，`vscode_neovim/install.sh` 装 Cursor/VS Code 嵌入，`ideavimrc/install.sh` 装 IdeaVim。仓库就是目标目录时跳过自复制。末步只刷新短入口和指针，不复制决策全文。`.agent/` 是真源，安全和 OS 隔离常驻，其余按路径加载，原生投影由 agent-config 的 `sync-project-agent.sh` 生成。

2) **Node 版本归属** — 每个环境按 script_tool `deploy.sh` → 本仓 `./install.sh` → agent-config `scripts/install-tools.sh` 执行。工具下限 ≥24.9，fnm default 必须 24.x 且 ≥24.9。所有平台安装与无头验收共用 `activate_node_default`，只 `fnm use default`，不安装 Node、不改 alias。缺失或不符时回到当前环境的 script_tool。

3) **多 OS 隔离** — Win10/11 共用 Git Bash；WSL、macOS、Linux 分别使用自己的 HOME、工具和 Neovim data。WSL 先核对 fnm、node、npm、uv 和 fnm 环境路径，再验证 npm prefix/root 为本机绝对路径。拒绝 Windows 盘、Roaming npm 和 Windows 可执行文件，保留 WSLg 本地 multishell。Linux 官方 fnm 可能需在当前 shell 补 `~/.local/share/fnm`。

4) **npm host** — 检查当前 `npm root -g` 下的 `neovim/bin/cli.js`，切换前缀后只补缺包。Windows 先展开 APPDATA 并准备 FNM_DIR，`_npm` 在已展开的 APPDATA 目录执行，不改用户 prefix/cache。安装失败只告警，不能虚报 Node host 可用。tree-sitter-cli 也只用当前环境。见 `scripts/deps/install_node.sh`、`TROUBLE_SHOOT.md`。

5) **Python host** — Windows 仅在当前进程优先 WinGet uv。默认 venv 是 `~/.config/nvim/venv/nvim-python`，`USE_SYSTEM_NVIM_VENV=1` 另选系统环境。不激活调用者 shell；用 `uv pip install --python` 定向升级，在同一解释器执行 `-I -c 'import pynvim'`。pip 自身升级可失败，解释器无效、包升级或导入失败必须返回错误。

6) **依赖与包管理器** — 清单见 `scripts/deps/manifest.sh`，Neovim ≥0.11。fd/rg 只补缺，Rust 走 rustup，C 编译器只检测。macOS 的 uv/fnm/rustup 不走 brew；`brew_noconfirm` 设 `HOMEBREW_NO_ASK=1` 与 `HOMEBREW_NO_BOTTLE_SOURCE_FALLBACK=1`，无 bottle 不源码编译。Linux pacman 与 Windows winget 隔离，winget 使用 `--source winget`。

7) **Mason** — 默认 `NVIM_SKIP_MASON=1`，补装用 `MasonToolsInstallSync`，不要异步 `MasonInstall` 后立即退出。注册表查询使用规范包名，例如 `lua-language-server` 和 `ruff`，不是 `lua_ls` 或 `ruff-lsp`。`mason-lspconfig` 禁自动启用。只运行一个安装实例，防止 staging 抢锁。

8) **无头验收与计时** — `bash scripts/headless_validate.sh` 默认跳过 Lazy 更新；全量用 `env NVIM_SKIP_LAZY_UPDATE=0`。`scripts/deps/headless_sync.lua` 就绪即结束，`NVIM_LAZY_WAIT_MS` 为等待上限（1–90000 毫秒），不是固定睡眠；超时须失败。checkhealth 有独立超时。`INSTALL_TIMING=1` 仅输出阶段、秒数和结果。隔离回归：`scripts/tests/test_deps.sh` 与 `scripts/tests/test_headless.sh`。

9) **健康检查与运行时** — 先 `nvim_runtime_probe` 用 `-u NONE` 查 `$VIMRUNTIME/syntax/syntax.vim`；仅 `nvim --version` 成功不能排除 apt 半安装。无头用 `-u init.lua`，报告清空 buftype 后写 `docs/nvim_checkhealth_final.log`。错误和 packer 残留须失败，允许项见 `.cursor/rules/headless-testing.mdc`。`luasnip_jsregexp_ready` 防重复构建，Windows 缺 make/MinGW 时可跳过可选构建。

10) **Windows 路径与环境** — `scripts/common.sh` 负责路径互转，`scripts/bash.cmd` 调 Bash，配置目录重定向用 Junction。Git Bash 向子进程传值用 `env VAR=val`；`run_nvim` 设 `MSYS2_ARG_CONV_EXCL=*`。不导出空 XDG_CONFIG_HOME；无头运行 `ensure_windows_user_env` 后 unset XDG_DATA_HOME，避免 MSYS 与 `%LOCALAPPDATA%` 两份 data。提交时 `vscode_neovim/settings.json` 不含本机 `neovimInitVimPaths`。

11) **代理** — `setup_default_proxy` 供安装与无头共用。本机默认 7890，WSL 优先宿主机，mirrored 可回环。原生 Linux 按 `PROXY_PROBE_PORTS` 探测，显式 `PROXY_PORT` 只查单端口；不可达跳过，`USE_PROXY=0` 关闭。成功时不在嵌入编辑器反复通知。

12) **启动链与路径** — `init.lua` → basic → keybindings → window_control → config.lazy → 插件，末尾探测 Python/Node host。`find_our_config_dir` 优先 init.lua 所在目录再查 stdpath/XDG，避免 MSYS 旧副本。lazy glob 与 lockfile 使用 `lua/config/paths.lua`，Windows 路径兼容两种分隔符，单条插件 spec 不拆分。Neovim 0.11 的 nvim-treesitter 用 master，main 需要 0.12+。

13) **跨编辑器选项与键位** — `lua/basic.lua` 为选项真源；vscode-neovim 先加载 basic 再覆盖 showtabline/mouse，LSP 键用 VSCodeNotify，与终端 lspconfig 双向核对。IdeaVim 手工翻译 `.ideavimrc`，冲突改前缀。演示按 `docs/PRACTICAL_VIM.md`：左 j、下 k、上 i、右 l；插入 h/H，词跳转 J/L，行尾 E，S 保存、Q 退出、R 重载，批量替换 `<leader>sr`。

14) **窗口与会话** — 用 winbuf，不用 bufferline；`<leader>wb` 均分，`<leader>wr` 留给 LSP。neo-tree 经 execute toggle，勿直接关闭窗口。会话 sidecar 为 `*.neo-tree.json`，保存前清理，加载后去空壳再聚焦；无头停用 persistence。mini.starter 由 UIEnter 打开，s/S 走 `config.neo_tree_session.load_session`。Git Bash 的 toggleterm 通过 `scripts/bash.cmd` 锚定 cwd，目录带空格须引号。

15) **插件选择** — picker 用 `snacks.picker`，hardtime 放行 snacks picker 的输入和列表；注释用 mini.comment。Windows 在无 gcc 时才由 `basic.lua` 补 MinGW 到 PATH。AI 入口为 `lua/plugins/code_ai_opencode.lua`，codecompanion 仅是候选，不据此新增插件或修改锁文件。
