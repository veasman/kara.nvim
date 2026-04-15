-- Semantic highlight overrides applied on top of kara-custom
-- (mini.base16) so the generic base16 mapping isn't too bland.
-- These are hand-tuned for readability against both light and dark
-- base16 palettes.
--
-- Called only when `theme.colorscheme == "kara-custom"`. The dedicated
-- plugin colorschemes (gruvbox/vague/nord) already ship their own
-- highlight groups and don't need these additions.

local M = {}

local function set_hl(group, spec)
    vim.api.nvim_set_hl(0, group, spec)
end

function M.apply(theme)
    if type(theme.palette) ~= "table" then
        return
    end

    local p = theme.palette
    local is_light = theme.variant == "light"

    if is_light then
        set_hl("CursorLine", { bg = p.base02 })
        set_hl("CursorColumn", { bg = p.base02 })
        set_hl("CursorLineNr", { fg = p.base0D, bg = p.base02, bold = true })
        set_hl("StatusLine", { fg = p.base06, bg = p.base02, bold = true })
        set_hl("StatusLineNC", { fg = p.base03, bg = p.base01 })
        set_hl("TabLine", { fg = p.base04, bg = p.base01 })
        set_hl("TabLineSel", { fg = p.base07, bg = p.base0D, bold = true })
        set_hl("Pmenu", { fg = p.base05, bg = p.base01 })
        set_hl("PmenuSel", { fg = p.base07, bg = p.base0D, bold = true })
        set_hl("Visual", { fg = p.base07, bg = p.base0D })
        set_hl("Search", { fg = p.base07, bg = p.base09, bold = true })
        set_hl("IncSearch", { fg = p.base00, bg = p.base0A, bold = true })

        set_hl("TelescopeNormal", { fg = p.base05, bg = p.base01 })
        set_hl("TelescopeBorder", { fg = p.base03, bg = p.base01 })
        set_hl("TelescopeTitle", { fg = p.base0D, bg = p.base01, bold = true })
        set_hl("TelescopeSelection", { fg = p.base07, bg = p.base0D, bold = true })
        set_hl("TelescopeMatching", { fg = p.base08, bold = true })

        set_hl("WinSeparator", { fg = p.base03, bg = "NONE" })
        set_hl("VertSplit", { fg = p.base03, bg = "NONE" })
        set_hl("LineNr", { fg = p.base04, bg = "NONE" })
    else
        set_hl("CursorLine", { bg = p.base01 })
        set_hl("CursorColumn", { bg = p.base01 })
        set_hl("CursorLineNr", { fg = p.base0A, bg = p.base01, bold = true })
        set_hl("StatusLine", { fg = p.base05, bg = p.base01, bold = true })
        set_hl("StatusLineNC", { fg = p.base03, bg = p.base01 })
        set_hl("TabLine", { fg = p.base03, bg = p.base01 })
        set_hl("TabLineSel", { fg = p.base00, bg = p.base0D, bold = true })
        set_hl("Pmenu", { fg = p.base05, bg = p.base01 })
        set_hl("PmenuSel", { fg = p.base00, bg = p.base0D, bold = true })

        set_hl("TelescopeNormal", { fg = p.base05, bg = p.base01 })
        set_hl("TelescopeBorder", { fg = p.base03, bg = p.base01 })
        set_hl("TelescopeTitle", { fg = p.base0D, bg = p.base01, bold = true })
        set_hl("TelescopeSelection", { fg = p.base00, bg = p.base0D, bold = true })
        set_hl("TelescopeMatching", { fg = p.base0A, bold = true })
    end
end

return M
