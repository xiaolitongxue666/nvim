#!/usr/bin/env bash
# fnm、Node、neovim host、tree-sitter CLI
# 跑在 script_tool deploy.sh 之后、agent-config install-tools.sh 之前。
# 工具兼容下限与当前环境的默认主版本是两条不同的约束。
_node_version_satisfies_nvim_policy() {
    local raw="${1:-}"
    [[ "${raw}" =~ ^v?([0-9]+)\.([0-9]+)(\.[0-9]+)?$ ]] || return 1
    local major="${BASH_REMATCH[1]}" minor="${BASH_REMATCH[2]}"
    (( major > 24 || (major == 24 && minor >= 9) ))
}

_node_default_satisfies_policy() {
    [[ "${1#v}" == 24.* ]] && _node_version_satisfies_nvim_policy "$1"
}

# Windows：展开 APPDATA，并把 FNM_DIR 指到该用户的 Roaming fnm。不调用 PowerShell。
_windows_prepare_fnm_dir() {
    [[ "${PLATFORM}" == "windows" ]] || return 0
    local val="${APPDATA:-}"
    if [[ -z "${val}" || "${val}" == *"%"* ]]; then
        if ! command -v cmd >/dev/null 2>&1; then
            log_error "cmd not available; cannot expand APPDATA for fnm"
            return 1
        fi
        val="$(MSYS2_ARG_CONV_EXCL='*' cmd //c echo %APPDATA% 2>/dev/null | tr -d '\r\n' || true)"
    fi
    val="${val//[$'\r\n']}"
    val="${val#"${val%%[![:space:]]*}"}"
    val="${val%"${val##*[![:space:]]}"}"
    if [[ -z "${val}" || "${val}" == *"%"* ]]; then
        log_error "Could not expand APPDATA; refusing to run fnm against a literal %APPDATA% directory"
        return 1
    fi
    export APPDATA="${val}"
    if [[ "${val}" == *\\* ]]; then
        export FNM_DIR="${val}\\fnm"
    else
        export FNM_DIR="${val}/fnm"
    fi
    return 0
}

# 安装与单独无头验收共用。先校验可执行文件，才允许运行 npm 查询路径。
activate_node_default() {
    local current_version="" query="" npm_path=""
    local hint="Re-run script_tool deploy.sh in this environment."
    _windows_prepare_fnm_dir || return 1
    if ! fnm_env_safe || ! nvim_local_command fnm \
        || ! nvim_local_path "${FNM_DIR:-${HOME}}" \
        || ! nvim_local_path "${FNM_MULTISHELL_PATH:-${HOME}}" || ! fnm use default; then
        log_error "Cannot activate the local fnm default. ${hint}"
        return 1
    fi
    hash -r
    if ! nvim_local_command node || ! nvim_local_command npm; then
        log_error "Local node and npm executables are required. ${hint}"
        return 1
    fi
    if ! current_version="$(node --version 2>/dev/null)" \
        || ! _node_default_satisfies_policy "${current_version%$'\r'}"; then
        log_error "The fnm default must be Node.js 24.x >=24.9.0. ${hint}"
        return 1
    fi
    NVIM_NPM_ROOT=""
    if [[ "${IS_WSL:-0}" == 1 ]]; then
        for query in prefix root; do
            if ! npm_path="$(npm "${query}" -g 2>/dev/null)" \
                || [[ "${npm_path}" != /* || "${npm_path}" == *$'\n'* ]] \
                || ! nvim_local_path "${npm_path%$'\r'}"; then
                log_error "Invalid or Windows npm global ${query} in WSL. ${hint}"
                return 1
            fi
        done
        NVIM_NPM_ROOT="${npm_path%$'\r'}"
    fi
    NODE_PATH="$(command -v node)"
    log_success "Node.js default ready: ${current_version%$'\r'}"
    log_info "Node.js path: ${NODE_PATH}"
}

setup_nodejs_environment() {
    activate_node_default || return 1

    # 检查 neovim npm 包是否已安装。只看当前环境的 npm prefix。
    if command -v npm >/dev/null 2>&1; then
        local appdata_for_npm=""
        if [[ "${PLATFORM}" == "windows" ]]; then
            if [[ -d "${SCRIPT_DIR}/%APPDATA%" ]]; then
                rm -rf "${SCRIPT_DIR}/%APPDATA%"
                log_info "Removed stray %APPDATA% directory from repo"
            fi
            appdata_for_npm="${APPDATA:-}"
            if [[ -z "${appdata_for_npm}" || "${appdata_for_npm}" == *"%"* ]]; then
                log_info "Could not get Windows APPDATA path, npm may create %APPDATA% in cwd"
                appdata_for_npm=""
            fi
        fi

        # Windows：在 cmd 内用已展开的 APPDATA 跑 npm，避免在项目根下创建 %APPDATA%
        _npm() {
            if [[ "${PLATFORM}" == "windows" && -n "${appdata_for_npm:-}" ]]; then
                local cmd_inner="cd /d \"${appdata_for_npm}\" && set APPDATA=${appdata_for_npm} && npm"
                local a e
                for a in "$@"; do
                    e="${a//\"/\\\"}"
                    cmd_inner="${cmd_inner} \\\"${e}\\\""
                done
                MSYS2_ARG_CONV_EXCL='*' cmd //c "${cmd_inner}"
            elif [[ "${PLATFORM}" == "windows" ]]; then
                MSYS2_ARG_CONV_EXCL='*' npm "$@"
            else
                npm "$@"
            fi
        }
        _npm_cleanup_stray() {
            [[ "${PLATFORM}" != "windows" ]] && return 0
            [[ -d "${SCRIPT_DIR}/%APPDATA%" ]] && rm -rf "${SCRIPT_DIR}/%APPDATA%"
            return 0
        }
        _read_npm_global_root() {
            local root=""
            if [[ -n "${NVIM_NPM_ROOT}" ]]; then
                printf '%s\n' "${NVIM_NPM_ROOT}"
                return 0
            fi
            root="$(_npm root -g 2>/dev/null)" || return 1
            root="${root%$'\r'}"
            root="${root##*$'\n'}"
            if [[ "${PLATFORM}" == windows ]]; then
                root="$(windows_path_to_unix "${root}")"
            fi
            printf '%s\n' "${root}"
        }

        local npm_global_root=""
        npm_global_root="$(_read_npm_global_root)" || return 1
        if [[ -n "${npm_global_root}" && "${npm_global_root}" != *"%"* && -f "${npm_global_root}/neovim/bin/cli.js" ]]; then
            NODE_HOST_PATH="${npm_global_root}/neovim/bin/cli.js"
            log_success "neovim npm package already installed"
            log_info "Neovim node host script: ${NODE_HOST_PATH}"
        else
            # 使用刚验证的 npm 全局目录，缺包不应改变用户的 prefix 或 cache。
            log_info "Installing neovim npm package..."
            local npm_status=0
            _npm install -g neovim >/dev/null 2>&1 || npm_status=$?
            if [[ "${npm_status}" -eq 0 ]]; then
                log_success "neovim npm package installed"
            else
                log_warning "neovim npm package install failed (exit ${npm_status}; Python venv remains the host)"
            fi
            _npm_cleanup_stray
            npm_global_root="$(_read_npm_global_root)" || return 1
            if [[ -n "${npm_global_root}" && "${npm_global_root}" != *"%"* && -f "${npm_global_root}/neovim/bin/cli.js" ]]; then
                NODE_HOST_PATH="${npm_global_root}/neovim/bin/cli.js"
                log_info "Neovim node host script: ${NODE_HOST_PATH}"
            elif [[ "${PLATFORM}" == "windows" && -z "${NODE_HOST_PATH:-}" ]]; then
                log_info "Neovim node host path not set (no valid cli.js in npm global)"
            fi
        fi
        _npm_cleanup_stray

        # tree-sitter CLI（建议 >= 0.26.1）
        if nvim_local_command tree-sitter; then
            log_info "Upgrading tree-sitter CLI..."
            _npm update -g tree-sitter-cli >/dev/null 2>&1 || true
            log_success "tree-sitter CLI ready"
        else
            log_info "Installing tree-sitter CLI (recommended >= 0.26.1)..."
            if _npm install -g tree-sitter-cli >/dev/null 2>&1; then
                log_success "tree-sitter CLI installed"
            else
                log_info "tree-sitter CLI installation failed, continuing"
            fi
        fi
        _npm_cleanup_stray
        if [[ "${PLATFORM}" == "windows" ]] && [[ -d "${SCRIPT_DIR}/%APPDATA%" ]]; then
            rm -rf "${SCRIPT_DIR}/%APPDATA%"
            log_info "Removed stray %APPDATA% directory created by npm"
        fi
    else
        log_info "npm not found, skipping npm package installation"
    fi
}
