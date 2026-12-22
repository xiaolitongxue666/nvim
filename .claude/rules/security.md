<!-- generated-from: .agent/rules/security.md -->

# 安全约束

- 仓库不放 API Key、token、私钥。
- 提交前 `vscode_neovim/settings.json` 勿含本机 `neovimInitVimPaths`。
- `.gitignore` 忽略本机 `.wslconfig` 与 `scripts/probe_login.ps1`。
- WSL 不读 `/mnt/c`、`/mnt/host` 上的 node、uv、nvim-data，也不改 Windows 包。
- 各环境 `$HOME`、fnm、npm、Neovim data 独立。

