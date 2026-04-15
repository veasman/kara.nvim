-- Per-colorscheme application dispatch.
--
-- `theme.colorscheme` names one of the built-in strategies below.
-- Each strategy configures a real nvim plugin colorscheme (gruvbox,
-- vague, nord) or the generic `kara-custom` mini.base16 path.
--
-- When an external plugin isn't installed, the strategy prints a
-- lazy-sync hint and falls back to the kara-custom path so the user
-- still gets theme'd output instead of default vim blue.

local transparency = require("kara.transparency")
local overrides = require("kara.overrides")

local M = {}

local function warn(msg)
    vim.schedule(function()
        vim.notify(msg, vim.log.levels.WARN)
    end)
end

local function after_apply(theme)
    if theme.transparent then
        transparency.apply()
    end
end

local function apply_gruvbox(theme)
    local ok, gruvbox = pcall(require, "gruvbox")
    if not ok then
        warn("kara.nvim: gruvbox.nvim not installed — falling back to kara-custom")
        M.kara_custom(theme)
        return
    end

    gruvbox.setup({
        transparent_mode = theme.transparent == true,
        italic = {
            strings = false,
            comments = false,
            operators = false,
            folds = false,
        },
    })
    vim.cmd.colorscheme("gruvbox")
    after_apply(theme)
end

local function apply_vague(theme)
    local ok, vague = pcall(require, "vague")
    if not ok then
        warn("kara.nvim: vague.nvim not installed — falling back to kara-custom")
        M.kara_custom(theme)
        return
    end

    vague.setup({ transparent = theme.transparent == true })
    vim.cmd.colorscheme("vague")
    after_apply(theme)
end

local function apply_nord(theme)
    -- shaunsingh/nord.nvim reads `vim.g.nord_disable_background` at
    -- its own plugin-config time; setting it here flips the toggle
    -- before we call colorscheme(). If the plugin isn't installed,
    -- fall through to kara-custom like the other dispatchers.
    vim.g.nord_disable_background = theme.transparent == true

    local ok = pcall(vim.cmd.colorscheme, "nord")
    if not ok then
        warn(
            "kara.nvim: nord colorscheme not installed "
                .. "— run :Lazy sync to fetch shaunsingh/nord.nvim, "
                .. "falling back to kara-custom for now"
        )
        M.kara_custom(theme)
        return
    end
    after_apply(theme)
end

function M.kara_custom(theme)
    local ok, mini = pcall(require, "mini.base16")
    if not ok then
        warn(
            "kara.nvim: mini.base16 not installed — install "
                .. "echasnovski/mini.base16 for kara-custom support"
        )
        return
    end

    if type(theme.palette) ~= "table" then
        warn("kara.nvim: theme.palette missing for kara-custom dispatch")
        return
    end

    mini.setup({
        palette = theme.palette,
        use_cterm = true,
    })

    vim.g.colors_name = "kara"
    after_apply(theme)
    overrides.apply(theme)
end

--- Route a loaded theme to its dispatcher.
--- @param theme table
function M.apply(theme)
    vim.o.termguicolors = true

    local dispatch = {
        gruvbox = apply_gruvbox,
        vague = apply_vague,
        nord = apply_nord,
        ["kara-custom"] = M.kara_custom,
    }

    local handler = dispatch[theme.colorscheme]
    if handler then
        handler(theme)
        return
    end

    -- Unknown colorscheme — try it as a bare vim command (user's own
    -- plugin might provide it). If that also fails, warn and bail.
    local ok = pcall(vim.cmd.colorscheme, theme.colorscheme)
    if not ok then
        warn(
            "kara.nvim: unknown colorscheme '"
                .. tostring(theme.colorscheme)
                .. "' — install a matching plugin or set a known one "
                .. "in your kara theme"
        )
    end
end

return M
