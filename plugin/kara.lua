-- Plugin bootstrap.
--
-- Runs once at nvim startup if the plugin is installed but the user
-- hasn't wired an explicit `require("kara").setup()` call in their
-- init. Sits here intentionally empty-ish — we DON'T auto-apply the
-- theme from the plugin dir because doing so would steal the
-- colorscheme from users who installed kara.nvim as one of several
-- available themes.
--
-- All initialization happens in `require("kara").setup()` or via
-- `:colorscheme kara`. This file exists so `:checkhealth kara` (and
-- future plugin autoloads) have a place to land without polluting
-- startup for users who just dropped kara.nvim in their plugin
-- directory for later use.

if vim.g.loaded_kara_nvim then
    return
end
vim.g.loaded_kara_nvim = true
