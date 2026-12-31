-- 先订阅再同步，避免 Lazy! update 期间 Mason 已开始或已完成而漏掉事件。
-- 仅等待当前进程的工作；不主动加载插件、不启动第二次安装。
local max_wait_ms = 90000
local poll_ms = 100
local timeout_ms = tonumber(vim.env.NVIM_LAZY_WAIT_MS) or max_wait_ms
if timeout_ms <= 0 or timeout_ms > max_wait_ms or timeout_ms % 1 ~= 0 then
    timeout_ms = max_wait_ms
end

local function sync()
    local pending = 0
    local function started()
        pending = pending + 1
    end
    local function finished()
        pending = math.max(0, pending - 1)
    end

    local tools_busy = false
    vim.api.nvim_create_autocmd("User", {
        pattern = { "MasonToolsStartingInstall", "MasonToolsUpdateCompleted" },
        callback = function(event)
            tools_busy = event.match == "MasonToolsStartingInstall"
        end,
    })
    local registry = package.loaded["mason-registry"]
    if registry and registry.on then
        registry:on("update:start", started)
        registry:on("update:success", finished)
        registry:on("update:failed", finished)
        registry:on("package:install:handle", function(handle)
            started()
            handle:once("closed", finished)
        end)
    end

    -- bang 使 Lazy 等待自己的任务。让已排队的 Mason 回调先运行一次。
    vim.cmd("Lazy! update")
    local drained = false
    vim.schedule(function()
        drained = true
    end)
    return vim.wait(timeout_ms, function()
        return drained and not tools_busy and pending == 0
    end, poll_ms)
end

local ok, ready = pcall(sync)
if not ok or not ready then
    vim.api.nvim_err_writeln(ok and "Mason wait timed out or was interrupted" or "Lazy/Mason sync failed")
    vim.cmd("cquit 1")
end
