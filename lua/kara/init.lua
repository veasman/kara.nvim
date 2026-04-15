-- kara.nvim — public API.
--
-- The plugin's entry point. Call `require("kara").setup(opts)` from
-- your lazy.nvim / packer config. `setup()` is idempotent, so calling
-- it multiple times is fine; the last call wins.
--
-- Minimal usage (accepts all defaults):
--
--   {
--     "veasman/kara.nvim",
--     priority = 1000,
--     lazy = false,
--     config = true,
--   }
--
-- Custom palette path:
--
--   require("kara").setup({
--     palette_path = "/home/me/.local/state/kara/generated/nvim-theme.lua",
--     transparent = true,
--     auto_reload = true,
--   })
--
-- After setup, the plugin registers a :KaraReloadTheme user command
-- and applies the active theme immediately.

local config = require("kara.config")
local theme_loader = require("kara.theme")
local applier = require("kara.apply")
local auto = require("kara.auto")

local M = {}

local state = {
    config = nil,
    last_source = nil,
}

--- Load the generated palette (or fallback) and apply it.
function M.apply()
    if not state.config then
        -- setup() wasn't called — run with defaults.
        state.config = config.resolve({})
    end

    local theme, source = theme_loader.load(state.config)
    theme = theme_loader.apply_overrides(theme, state.config)
    state.last_source = source

    applier.apply(theme)

    if source == "fallback" then
        vim.schedule(function()
            vim.notify(
                "kara.nvim: generated palette not found at "
                    .. state.config.palette_path
                    .. " — using bundled Nord fallback. Run "
                    .. "`kara-beautify apply <theme>` to generate one.",
                vim.log.levels.INFO
            )
        end)
    end
end

--- Configure the plugin and run the first apply. Safe to call
--- multiple times; the last call's options win.
function M.setup(opts)
    state.config = config.resolve(opts)

    -- User command exposed first so `:KaraReloadTheme` is callable
    -- even if the first apply fails (e.g., missing mini.base16).
    vim.api.nvim_create_user_command("KaraReloadTheme", function()
        M.apply()
    end, {
        desc = "Reload the active kara theme from the generated palette file",
    })

    -- File-watcher + server socket.
    auto.install(state.config, M.apply)

    -- First apply. Wrapped so a theme-loading error doesn't crash
    -- the whole init.lua during lazy plugin config.
    local ok, err = pcall(M.apply)
    if not ok then
        vim.schedule(function()
            vim.notify(
                "kara.nvim: first apply failed: " .. tostring(err),
                vim.log.levels.ERROR
            )
        end)
    end
end

--- Return the last-resolved config. Useful for debugging.
function M.get_config()
    return state.config
end

--- Where the last apply's theme came from: "generated", "fallback",
--- or nil if setup hasn't run yet.
function M.source()
    return state.last_source
end

return M
