---
paths:
  - "*.lua"
  - "*.sh"
  - "*.cmd"
  - "lua/**"
  - "scripts/**"
  - "vscode_neovim/**"
  - "ideavimrc/**"
---

<!-- generated-from: .agent/rules/coding.md -->

# 编码规范

- 路径处理保持可移植，仓库内路径尽量用 POSIX 风格。Windows 外出调用时再规范化分隔符。
- 平台逻辑用显式检查门控，并提供安全回退。不要假设原生 Windows 有 `/bin/bash`；可用 `scripts/bash.cmd`。
- 不要假设 `$APPDATA`、`%APPDATA%`、`$XDG_CONFIG_HOME` 一定存在，按环境顺序解析。
- Shell 与 Lua 保持 LF。
- 新的安装行为必须幂等，且在各支持平台上可重复执行。
- 包管理器分支隔离：macOS 的 uv / fnm / rustup 走官方安装器，不走 Homebrew。
- 多 OS 与 WSL 细则见 `.cursor/rules/cross-os-wsl-compat.mdc`。

