-- Theme file loader + validation.
--
-- kara-beautify writes a Lua table to `palette_path` on every apply.
-- The shape matches kara-theme/src/render/nvim.rs::render_nvim_theme:
--
--   return {
--     engine      = "kara-beautify",
--     name        = "default:nord",
--     colorscheme = "nord" | "gruvbox" | "vague" | "kara-custom",
--     variant     = "dark" | "light",
--     transparent = true | false,
--     primary     = "#RRGGBB",
--     palette     = {
--       base00 = "#...", base01 = "#...", ..., base0F = "#...",
--     },
--   }
--
-- `load()` returns (theme, source) where source is "generated",
-- "fallback", or nil on hard error. Callers pattern-match on it to
-- show the right notification message.

local M = {}

--- Read and `dofile` the generated palette path. Returns nil on
--- any error (file missing, parse error, returned-non-table).
--- @param path string
--- @return table|nil
local function load_generated(path)
    if vim.fn.filereadable(path) ~= 1 then
        return nil
    end

    local ok, theme = pcall(dofile, path)
    if not ok then
        vim.schedule(function()
            vim.notify(
                "kara.nvim: failed to dofile " .. path .. ": " .. tostring(theme),
                vim.log.levels.WARN
            )
        end)
        return nil
    end

    if type(theme) ~= "table" then
        vim.schedule(function()
            vim.notify(
                "kara.nvim: " .. path .. " did not return a table",
                vim.log.levels.WARN
            )
        end)
        return nil
    end

    return theme
end

--- Load the active theme — generated if available, fallback otherwise.
--- @param cfg table resolved config from config.resolve()
--- @return table theme
--- @return "generated" | "fallback" source
function M.load(cfg)
    local generated = load_generated(cfg.palette_path)
    if generated then
        return generated, "generated"
    end
    return cfg.fallback, "fallback"
end

--- Shallow merge of cfg overrides onto the theme. Currently only
--- handles `cfg.transparent` (nil → honor theme, true/false → override).
--- @param theme table
--- @param cfg table
--- @return table
function M.apply_overrides(theme, cfg)
    if cfg.transparent == nil then
        return theme
    end
    return vim.tbl_extend("force", theme, { transparent = cfg.transparent })
end

return M
