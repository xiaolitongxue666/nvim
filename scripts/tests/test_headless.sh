#!/usr/bin/env bash
# 在临时配置中用真实 Neovim 执行等待逻辑，不加载用户插件或访问网络。
set -euo pipefail
scripts="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if ! command -v nvim >/dev/null 2>&1; then
    echo "[SKIP] Neovim is not installed"
    exit 0
fi
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir -p "${work}/bin" "${work}/docs" "${work}/scripts/deps"
cp "${scripts}/common.sh" "${scripts}/headless_validate.sh" "${work}/scripts/"
cp "${scripts}/deps/"* "${work}/scripts/deps/"
export REAL_NVIM
REAL_NVIM="$(command -v nvim)"
export HOME="${work}" XDG_CONFIG_HOME="${work}/config" XDG_DATA_HOME="${work}/data"
export XDG_CACHE_HOME="${work}/cache" XDG_STATE_HOME="${work}/state" USE_PROXY=0
unset NVIM_VENV_BIN_DIR FNM_DIR FNM_MULTISHELL_PATH VIMINIT EXINIT
export PATH="${work}/bin:${PATH}"
cat > "${work}/bin/fnm" <<'EOF'
#!/bin/sh
case "$1" in env) echo ':' ;; use) test "$2" = default ;; *) exit 1 ;; esac
EOF
cat > "${work}/bin/node" <<'EOF'
#!/bin/sh
echo v24.9.1
EOF
cat > "${work}/bin/npm" <<'EOF'
#!/bin/sh
case "$1" in prefix) echo "$HOME" ;; root) echo "$HOME/lib/node_modules" ;; *) exit 1 ;; esac
EOF
cat > "${work}/bin/cmd" <<'EOF'
#!/bin/sh
echo "$HOME"
EOF
cat > "${work}/bin/nvim" <<'EOF'
#!/bin/sh
case "$*" in
    *"sleep 90"*) echo "Fixed wait detected" >&2; exit 1 ;;
    *"checkhealth "*) printf '%s\n' "${HEALTH:-- OK}" > docs/nvim_checkhealth_final.log ;;
    *"luasnip-jsregexp"*) exit 0 ;;
    *) exec "$REAL_NVIM" "$@" ;;
esac
EOF
chmod +x "${work}/bin/"*
cat > "${work}/init.lua" <<'EOF'
vim.api.nvim_create_user_command("Lazy", function(opts)
    assert(opts.bang and opts.args == "update")
    vim.fn.writefile({ "started" }, "lazy")
    vim.api.nvim_exec_autocmds("User", { pattern = "MasonToolsStartingInstall" })
    if vim.env.STALL ~= "1" then
        vim.defer_fn(function()
            vim.fn.writefile({ "ready" }, "mason")
            vim.api.nvim_exec_autocmds("User", { pattern = "MasonToolsUpdateCompleted" })
        end, 150)
    end
end, { nargs = "+", bang = true })
EOF
validate() {
    env "$@" bash "${work}/scripts/headless_validate.sh" > "${work}/out" 2>&1
}
validate INSTALL_TIMING=0 NVIM_SKIP_LAZY_UPDATE=1
[[ ! -f "${work}/lazy" ]] && ! grep -F '[TIMING]' "${work}/out" >/dev/null || exit 1
echo "[PASS] Fast validation skips Lazy and timing"
if ! validate INSTALL_TIMING=1 NVIM_SKIP_LAZY_UPDATE=0 NVIM_LAZY_WAIT_MS=3000 STALL=0; then
    cat "${work}/out" >&2
    exit 1
fi
[[ -f "${work}/mason" ]]
grep -E '\[TIMING\] stage=headless.sync seconds=[0-9]+ result=ok$' "${work}/out" >/dev/null
echo "[PASS] Full validation waits for Mason completion"
if validate INSTALL_TIMING=1 NVIM_SKIP_LAZY_UPDATE=0 NVIM_LAZY_WAIT_MS=200 STALL=1; then
    echo "[FAIL] Stalled Mason sync returned success" >&2
    exit 1
fi
grep -E '\[TIMING\] stage=headless.sync seconds=[0-9]+ result=failed$' "${work}/out" >/dev/null
echo "[PASS] Stalled sync is bounded and reports failure"
if validate INSTALL_TIMING=1 NVIM_SKIP_LAZY_UPDATE=1 'HEALTH=- ERROR fixture-secret'; then
    echo "[FAIL] checkhealth error returned success" >&2
    exit 1
fi
grep -E '\[TIMING\] stage=headless.checkhealth seconds=[0-9]+ result=failed$' "${work}/out" >/dev/null
if grep -E '\[TIMING\].*fixture-secret' "${work}/out" >/dev/null; then exit 1; fi
echo "[PASS] checkhealth failure retained and timing omits command data"
