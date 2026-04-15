" kara.nvim — colorscheme entry point.
"
" This file exists so `:colorscheme kara` works as a standard nvim
" command. It defers all actual work to `require("kara").apply()`
" which loads the generated palette from kara-beautify (or the
" bundled Nord fallback) and dispatches to the right plugin.
"
" Users who don't explicitly call `require("kara").setup()` in their
" init but do `:colorscheme kara` still get a working theme — the
" Lua side treats missing setup as "use defaults".

if exists('g:colors_name')
    hi clear
endif

lua require("kara").apply()

let g:colors_name = 'kara'
