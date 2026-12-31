#!/usr/bin/env bash
# uv venv 与 pynvim

# 设置 Python 环境（使用 uv 管理）
setup_python_environment() {
    # Windows 当前进程改用 winget 的 uv，避免 PATH 上更早的 Chocolatey 副本创建 venv。
    if declare -F prefer_windows_winget_uv >/dev/null 2>&1; then
        prefer_windows_winget_uv
    fi
    if ! nvim_local_command uv; then
        log_error "A local uv executable is required"
        return 1
    fi
    log_info "Setting up Python environment with uv..."

    # 检查是否使用系统级安装
    local use_system_venv="${USE_SYSTEM_NVIM_VENV:-0}"

    # 确定虚拟环境路径
    if [[ "${use_system_venv}" == "1" ]]; then
        # 系统级安装：所有用户共享
        VENV_PATH="/usr/local/share/nvim/venv/nvim-python"
        log_info "Using system-wide Neovim Python environment (shared by all users)"
    else
        # 用户级安装：每个用户独立
        VENV_PATH="${HOME}/.config/nvim/venv/nvim-python"
        log_info "Using user-specific Neovim Python environment"
    fi

    log_info "Virtual environment path: ${VENV_PATH}"

    # 创建虚拟环境目录
    nvim_local_path "${VENV_PATH}" || return 1
    ensure_directory "$(dirname "${VENV_PATH}")" || return 1

    # 如果虚拟环境已存在，则更新包
    if [[ -d "${VENV_PATH}" ]]; then
        log_info "Virtual environment already exists, will update packages"
    else
        log_info "Creating virtual environment..."
        uv venv "${VENV_PATH}" || {
            log_error "Failed to create virtual environment"
            return 1
        }
        log_success "Virtual environment created"
    fi

    # 不激活调用者的 shell；升级与导入都绑定到同一解释器。
    VENV_PYTHON="${VENV_PATH}/bin/python"
    if [[ "${PLATFORM}" == "windows" && -d "${VENV_PATH}/Scripts" ]]; then
        VENV_PYTHON="${VENV_PATH}/Scripts/python.exe"
        [[ -f "${VENV_PYTHON}" ]] || VENV_PYTHON="${VENV_PATH}/Scripts/python"
    fi
    if ! nvim_local_path "${VENV_PYTHON}" || [[ ! -x "${VENV_PYTHON}" ]]; then
        log_error "Missing or invalid Python interpreter in the Neovim venv"
        return 1
    fi

    # pip 本身仍为可选；uv pip 不依赖 venv 已装 pip。
    if ! uv pip install --python "${VENV_PYTHON}" --upgrade pip >/dev/null 2>&1; then
        log_warning "pip upgrade failed; continuing with uv"
    fi

    log_info "Installing/upgrading Python packages: ${NVIM_PYTHON_PACKAGES[*]}"
    if ! run_with_timeout 600 uv pip install --python "${VENV_PYTHON}" -U "${NVIM_PYTHON_PACKAGES[@]}"; then
        log_error "Neovim Python package upgrade failed"
        return 1
    fi
    if ! "${VENV_PYTHON}" -I -c 'import pynvim'; then
        log_error "Cannot import pynvim in the Neovim venv"
        return 1
    fi
    log_success "Python packages install/upgrade completed"
}

