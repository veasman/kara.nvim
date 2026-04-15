-- kara.nvim — plugin config + defaults.
--
-- The user-facing API surface is:
--
--   require("kara").setup({
--     palette_path = "/custom/path/to/palette.lua",  -- optional
--     auto_reload  = true,                            -- default true
--     serverstart  = true,                            -- default true
--     transparent  = nil,                             -- nil = honor theme
--     fallback     = { ... },                         -- opts for when the
--                                                     -- generated palette
--                                                     -- doesn't exist yet
--   })
--
-- Every field is optional. Calling setup() with no args applies the
-- defaults below and is the right thing for 95% of users.

local M = {}

-- Default location kara-beautify writes its generated nvim palette.
-- kara-beautify/src/state/paths.rs::nvim_theme_path mirrors this so
-- the two sides stay in sync.
local function default_palette_path()
    return vim.fn.expand("$XDG_STATE_HOME") ~= "$XDG_STATE_HOME"
        and vim.fn.expand("$XDG_STATE_HOME/kara/generated/nvim-theme.lua")
        or vim.fn.expand("~/.local/state/kara/generated/nvim-theme.lua")
end

-- Bundled fallback palette — Nord, picked because it matches the
-- default kara theme's nord variant out of the box. Used when the
-- generated palette file doesn't exist (first run before
-- kara-beautify apply has happened, or users who installed kara.nvim
-- without installing kara-beautify at all).
--
-- Format is exactly what render_nvim_theme() in kara-theme produces,
-- so the plugin can't tell fallback vs generated apart after loading.
local function default_fallback()
    return {
        engine = "kara.nvim:fallback",
        name = "kara-fallback",
        colorscheme = "kara-custom",
        variant = "dark",
        transparent = true,
        primary = "#88c0d0",
        palette = {
            base00 = "#2e3440",
            base01 = "#3b4252",
            base02 = "#434c5e",
            base03 = "#4c566a",
            base04 = "#d8dee9",
            base05 = "#e5e9f0",
            base06 = "#eceff4",
            base07 = "#eceff4",
            base08 = "#bf616a",
            base09 = "#d08770",
            base0A = "#ebcb8b",
            base0B = "#a3be8c",
            base0C = "#88c0d0",
            base0D = "#81a1c1",
            base0E = "#b48ead",
            base0F = "#5e81ac",
        },
    }
end

M.defaults = {
    -- Absolute path to the generated palette file. Defaults to
    -- $XDG_STATE_HOME/kara/generated/nvim-theme.lua. kara-beautify
    -- writes this on every `apply`.
    palette_path = default_palette_path(),

    -- When true, install a BufFilePost / FileChangedShellPost autocmd
    -- on the palette path so the theme re-applies automatically when
    -- kara-beautify rewrites the file. Combined with the :KaraReloadTheme
    -- user command + serverstart socket for push-based reloads.
    auto_reload = true,

    -- Register a predictable Unix socket at /tmp/nvim-kara-<pid>.sock
    -- via vim.fn.serverstart(). kara-beautify's reload path globs this
    -- pattern and calls :KaraReloadTheme via nvim --server --remote-send,
    -- which is how theme switches from `kara-beautify toggle` reach
    -- running nvim instances. Disable if you already manage nvim
    -- sockets yourself.
    serverstart = true,

    -- nil  → honor theme.transparent from the generated palette file
    -- true → force transparent Normal/NormalFloat/SignColumn regardless
    -- false → force opaque regardless
    transparent = nil,

    -- Palette applied when the generated file doesn't exist. See
    -- `default_fallback()` for the default Nord values. Override by
    -- passing your own table with the same shape.
    fallback = default_fallback(),
}

function M.resolve(opts)
    opts = opts or {}
    return vim.tbl_deep_extend("force", M.defaults, opts)
end

return M
