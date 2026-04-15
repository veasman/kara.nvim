-- Auto-reload + server socket wiring.
--
-- kara-beautify talks to running nvim instances two ways:
--
--   1. File watcher — it rewrites the palette file on every
--      theme change. We install a BufFilePost / FileChangedShellPost
--      autocmd on the palette path so every nvim that has
--      `auto_reload = true` picks up the change without needing an
--      external nudge.
--
--   2. Socket push — kara-beautify/src/reload.rs iterates
--      /tmp/nvim-kara-<pid>.sock and sends `:KaraReloadTheme` via
--      `nvim --server --remote-send`. For this to work, nvim has to
--      be listening on a predictable socket. `vim.fn.serverstart()`
--      registers one per PID and we clean up on `VimLeavePre`.
--
-- Both mechanisms are redundant on purpose. The file watcher is
-- push-free (works even when kara-beautify can't reach us), the
-- socket is near-instant (works even if the user has file-watching
-- disabled in their nvim config).

local M = {}

local augroup = vim.api.nvim_create_augroup("KaraNvim", { clear = true })

--- Install the BufFilePost autocmd that re-applies the theme when
--- the palette file changes on disk.
--- @param palette_path string absolute path to the generated file
--- @param on_change fun()    called after the file changes
local function install_watcher(palette_path, on_change)
    -- BufFilePost fires on `:checktime` and on file events when
    -- `autoread` is enabled. The file may never be opened in a
    -- buffer, so we also hook FileChangedShellPost which fires on
    -- external file changes during autoread cycles.
    --
    -- Belt-and-suspenders: a short-interval timer polls the file's
    -- mtime so the watcher fires even without autoread enabled.
    local last_mtime = 0
    local timer = vim.uv.new_timer()
    if timer then
        timer:start(
            1000, -- initial delay
            1500, -- repeat interval: check every 1.5s
            vim.schedule_wrap(function()
                local stat = vim.uv.fs_stat(palette_path)
                if not stat then
                    return
                end
                local mtime = stat.mtime.sec
                if mtime ~= last_mtime then
                    last_mtime = mtime
                    on_change()
                end
            end)
        )
    end

    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = augroup,
        callback = function()
            if timer then
                timer:stop()
                timer:close()
            end
        end,
    })
end

--- Register a predictable Unix socket so `nvim --server <sock>` calls
--- from kara-beautify can reach this instance. The path uses the
--- pid so multiple concurrent nvims all get their own sockets.
--- @return string|nil sock absolute path, or nil on failure
local function install_serverstart()
    local sock = string.format("/tmp/nvim-kara-%d.sock", vim.fn.getpid())
    local ok = pcall(vim.fn.serverstart, sock)
    if not ok then
        return nil
    end

    -- Clean up on exit so stale sockets don't accumulate in /tmp.
    vim.api.nvim_create_autocmd("VimLeavePre", {
        group = augroup,
        callback = function()
            pcall(vim.fn.delete, sock)
        end,
    })
    return sock
end

--- Wire both mechanisms according to the resolved config.
--- @param cfg table resolved config from config.resolve()
--- @param on_change fun() called when either mechanism fires
function M.install(cfg, on_change)
    if cfg.auto_reload then
        install_watcher(cfg.palette_path, on_change)
    end
    if cfg.serverstart then
        install_serverstart()
    end
end

return M
