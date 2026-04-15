# kara.nvim

Neovim colorscheme companion for [kara](https://github.com/veasman/kara) —
reads the palette `kara-beautify` generates on every theme apply and
routes it to the right plugin colorscheme so your editor stays in sync
with the rest of your desktop.

- **Live reload** on every `kara-beautify apply` — no manual
  `:colorscheme` call needed after switching themes.
- **Plugin dispatch**: routes known variants (`nord`, `gruvbox`,
  `vague`) to their hand-tuned plugin colorschemes and falls back to
  a generic base16 palette (`kara-custom`, via `mini.base16`) for
  anything else.
- **Usable standalone** without kara-beautify — ships with a bundled
  Nord fallback palette so the plugin works even if you never run
  the daemon.
- **Pure Lua**, zero runtime dependencies beyond Neovim 0.9+. The
  plugin colorschemes (`shaunsingh/nord.nvim`,
  `ellisonleao/gruvbox.nvim`, `vague-theme/vague.nvim`,
  `echasnovski/mini.base16`) are optional — missing plugins
  gracefully fall back to a warning + bundled defaults.

## Installation

### [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
    "veasman/kara.nvim",
    lazy = false,
    priority = 1000,
    config = function()
        require("kara").setup({
            -- All fields optional. Shown with their defaults.
            -- palette_path = vim.fn.expand("~/.local/state/kara/generated/nvim-theme.lua"),
            -- auto_reload  = true,
            -- serverstart  = true,
            -- transparent  = nil,   -- nil = honor theme; true/false overrides
        })
        vim.cmd.colorscheme("kara")
    end,

    -- Optional — install the plugin colorschemes kara.nvim dispatches
    -- to for the default kara theme's variants. Remove any you don't
    -- use; the kara-custom path picks up the slack via mini.base16.
    dependencies = {
        "shaunsingh/nord.nvim",
        "ellisonleao/gruvbox.nvim",
        "vague-theme/vague.nvim",
        "echasnovski/mini.base16",
    },
}
```

### [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use({
    "veasman/kara.nvim",
    config = function()
        require("kara").setup()
        vim.cmd.colorscheme("kara")
    end,
    requires = {
        "shaunsingh/nord.nvim",
        "ellisonleao/gruvbox.nvim",
        "vague-theme/vague.nvim",
        "echasnovski/mini.base16",
    },
})
```

### [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'veasman/kara.nvim'
Plug 'shaunsingh/nord.nvim'       " optional
Plug 'ellisonleao/gruvbox.nvim'   " optional
Plug 'vague-theme/vague.nvim'     " optional
Plug 'echasnovski/mini.base16'    " optional

" in init.lua:
lua require('kara').setup()
colorscheme kara
```

## How it works

`kara-beautify` writes a Lua palette file on every theme apply:

```
~/.local/state/kara/generated/nvim-theme.lua
```

The file is a plain `return { ... }` table:

```lua
return {
    engine      = "kara-beautify",
    name        = "default:nord",
    colorscheme = "nord",
    variant     = "dark",
    transparent = true,
    primary     = "#88c0d0",
    palette     = {
        base00 = "#2e3440", base01 = "#3b4252",
        base02 = "#434c5e", base03 = "#4c566a",
        -- ... base0F
    },
}
```

kara.nvim does three things with it:

1. **`dofile`** it into memory. If the file doesn't exist yet (you
   installed the plugin before running kara-beautify, or you don't
   use kara-beautify at all) the plugin silently substitutes a
   bundled Nord fallback so the colorscheme still works.

2. **Dispatch on `colorscheme`**:
   - `"nord"`     → calls `require("nord").setup()` (shaunsingh/nord.nvim)
   - `"gruvbox"`  → calls `require("gruvbox").setup()` (ellisonleao/gruvbox.nvim)
   - `"vague"`    → calls `require("vague").setup()` (vague-theme/vague.nvim)
   - `"kara-custom"` → calls `require("mini.base16").setup()` with
     the palette table and applies semantic override highlights on
     top (readable StatusLine, Telescope, CursorLine, etc.)
   - anything else → tries as a bare `vim.cmd.colorscheme()` call
     (for users who install their own plugin colorschemes and
     reference them from a custom kara theme)

3. **Auto-reload** when kara-beautify rewrites the file. Two
   mechanisms in parallel:
   - A 1.5-second mtime poll on the palette file (cheap — one
     `stat` per interval, re-applies only when the mtime actually
     changes)
   - A predictable Unix socket at `/tmp/nvim-kara-<pid>.sock`
     registered via `vim.fn.serverstart()`, which
     `kara-beautify`'s reload path targets with
     `nvim --server <sock> --remote-send "<Esc>:KaraReloadTheme<CR>"`

The redundancy means themes propagate into your editor within ~1.5s
even when kara-beautify can't reach you directly (e.g., remote nvim
over SSH).

## Configuration

All fields are optional:

```lua
require("kara").setup({
    -- Where to load the generated palette from. Defaults to the
    -- standard kara-beautify path under $XDG_STATE_HOME.
    palette_path = vim.fn.expand("~/.local/state/kara/generated/nvim-theme.lua"),

    -- Watch the palette file for mtime changes and re-apply
    -- automatically. Default true.
    auto_reload = true,

    -- Register /tmp/nvim-kara-<pid>.sock via serverstart so
    -- kara-beautify can push reloads to this instance. Default true.
    serverstart = true,

    -- Force transparent backgrounds regardless of what the theme
    -- says. nil = honor the theme's transparent field. Default nil.
    transparent = nil,

    -- Palette applied when the generated file doesn't exist yet.
    -- Defaults to a Nord variant so a fresh kara.nvim install looks
    -- decent without needing kara-beautify at all.
    fallback = {
        engine = "kara.nvim:fallback",
        name = "kara-fallback",
        colorscheme = "kara-custom",
        variant = "dark",
        transparent = true,
        primary = "#88c0d0",
        palette = {
            base00 = "#2e3440", base01 = "#3b4252",
            -- ... standard Nord base16 mapping
        },
    },
})
```

## Commands

- **`:KaraReloadTheme`** — Re-reads the palette file and re-applies
  the theme. Invoked automatically on file change, but useful for
  manual reload or for binding to a keymap.

## Wiring into a kara desktop

The full flow from `mod+Shift+t` (or any other theme trigger) down to
your running nvim looks like this:

```
┌──────────────────────┐
│   kara-beautify      │    1. You run `kara-beautify toggle`
│     daemon           │       (or apply / set_variant via IPC).
│                      │
│   writes:            │    2. Daemon resolves the theme and writes
│   nvim-theme.lua  ───┼──►    ~/.local/state/kara/generated/nvim-theme.lua
│                      │       with the new palette.
└──────────┬───────────┘
           │
           │                 3. Daemon also iterates
           ▼                    /tmp/nvim-kara-*.sock and sends
  ┌──────────────────┐           :KaraReloadTheme to each listening
  │  running nvim    │◄──        nvim instance.
  │                  │
  │  kara.nvim:      │         4. kara.nvim receives either the
  │  ├─ 1.5s mtime   │             :KaraReloadTheme command OR the
  │  │  poll fires   │             mtime poll fires — both call
  │  │               │             require("kara").apply().
  │  ├─ or reload    │
  │  │  push from    │         5. apply() dofile's the palette,
  │  │  kara-beautify│             dispatches on .colorscheme, and
  │  │               │             your editor matches the rest of
  │  └─ applies      │             the desktop within ~1.5 seconds.
  │     theme        │
  └──────────────────┘
```

### Prerequisites

1. **Install kara** (the compositor + beautify daemon). See the
   [kara repo](https://github.com/veasman/kara) for build
   instructions. After `doas make install`, you should have:
   - `kara-gate` — the compositor binary
   - `kara-beautify` — the theme daemon + CLI
   - `/usr/share/kara/themes/default/` — bundled default theme

2. **Install kara.nvim** via your plugin manager — see
   [Installation](#installation) above. The default config assumes
   kara-beautify is installed.

3. **Autostart the beautify daemon**. Add this to your
   `~/.config/kara/kara-gate.conf`:

   ```
   autostart {
       run "kara-beautify daemon"
   }
   ```

   (The daemon is additive — kara.nvim also works if you run
   `kara-beautify apply` manually from a shell.)

### First apply

From any shell:

```sh
kara-beautify apply default
```

This writes the palette file to
`~/.local/state/kara/generated/nvim-theme.lua`. If nvim is running
and kara.nvim is set up, you'll see your editor flip to the
default theme's variant within a second or two. Any nvim you
launch after this point inherits the active theme on startup.

### Switching themes from nvim

kara.nvim isn't a theme-switcher — it's a theme-consumer. To change
themes, call kara-beautify from any terminal or bind the CLI to a
keymap:

```lua
-- Cycle to the next variant of the current theme
vim.keymap.set("n", "<leader>tn", function()
    vim.system({ "kara-beautify", "toggle" })
end, { desc = "kara: next variant" })

-- Jump to a specific theme + variant
vim.keymap.set("n", "<leader>tg", function()
    vim.system({ "kara-beautify", "apply", "default", "--variant", "gruvbox" })
end, { desc = "kara: gruvbox" })
```

Every other running kara-consumer (the compositor's bar and
borders, foot terminals, tmux, fzf, GTK apps, Firefox) picks up the
same theme at the same time.

### Troubleshooting

**`:KaraReloadTheme` says "generated palette not found"**
kara-beautify hasn't written the palette file yet. Run
`kara-beautify apply default` once from a shell. Subsequent
toggles keep it updated.

**The theme looks bland — just base16 defaults**
You're in the `kara-custom` dispatch path, probably because the
theme variant's preset doesn't map to a dedicated plugin. Install
the optional dependencies listed in the
[Installation](#installation) section (nord.nvim, gruvbox.nvim,
vague.nvim, mini.base16) so kara.nvim can dispatch to the hand-
tuned plugin colorschemes.

**kara-beautify toggle doesn't reach nvim**
Check that `/tmp/nvim-kara-<pid>.sock` exists for your nvim's
PID — `ls /tmp/nvim-kara-*.sock`. If it doesn't, you probably
started nvim before kara.nvim's `setup()` ran; close and reopen
nvim, or run `:lua require("kara").setup()` manually. The mtime
poll will pick up changes regardless as a fallback.

**Multiple nvim instances**
Each nvim gets its own `/tmp/nvim-kara-<pid>.sock` and listens
independently. kara-beautify reload targets all of them. No extra
config needed.

## Standalone use (no kara-beautify)

Install the plugin, pick a fallback palette that suits you, and
the plugin works as a regular colorscheme:

```lua
require("kara").setup({
    fallback = {
        colorscheme = "kara-custom",
        variant     = "dark",
        transparent = false,
        palette     = require("my.base16.palette"),
    },
})
vim.cmd.colorscheme("kara")
```

With this setup you get kara.nvim's semantic override logic
(readable Telescope, CursorLine, StatusLine) layered on top of any
base16 palette of your choice — no kara-beautify daemon required.

## License

MIT. See [LICENSE](LICENSE).
