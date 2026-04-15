-- Transparent-background highlight overrides.
--
-- Called after the base colorscheme has been applied when
-- `theme.transparent == true`. Sets every background-sensitive
-- group to NONE so the user's terminal / wallpaper / compositor
-- shows through.

local M = {}

local BG_NONE_GROUPS = {
    "Normal",
    "NormalNC",
    "NormalFloat",
    "FloatBorder",
    "SignColumn",
    "EndOfBuffer",
    "LineNr",
    "CursorLineNr",
    "StatusLine",
    "StatusLineNC",
    "VertSplit",
    "WinSeparator",
    "TabLine",
    "TabLineFill",
    -- nvim-tree / neo-tree / oil
    "NvimTreeNormal",
    "NvimTreeNormalNC",
    "NeoTreeNormal",
    "NeoTreeNormalNC",
    "OilFloat",
    -- Telescope
    "TelescopeNormal",
    "TelescopeBorder",
    "TelescopePromptNormal",
    "TelescopePromptBorder",
    "TelescopeResultsNormal",
    "TelescopeResultsBorder",
    "TelescopePreviewNormal",
    "TelescopePreviewBorder",
}

function M.apply()
    for _, group in ipairs(BG_NONE_GROUPS) do
        vim.api.nvim_set_hl(0, group, { bg = "NONE" })
    end
end

return M
