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
  - ".github/workflows/**"
---

<!-- generated-from: .agent/rules/testing.md -->

# 测试规范

- 标准验收：`./install.sh`，或单独跑 `bash scripts/headless_validate.sh`。
- Git Bash 传环境变量必须用 `env VAR=val`。
- 无头须 `-u init.lua`。checkhealth 落盘到 `docs/nvim_checkhealth_final.log`。
- 务实 grep 失败条件与白名单见 `.cursor/rules/headless-testing.mdc`。
- 依赖模块测试：`bash scripts/tests/test_deps.sh`。
- 插件升级或 `lazy-lock.json` 变更后重跑无头验收。

