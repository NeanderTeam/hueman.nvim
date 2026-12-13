![hueman.nvim banner](banner.jpeg)

# hueman.nvim

A standalone Neovim colorscheme fed by the [hueman](https://github.com/NeanderTeam/hueman)
CLI. hueman renders a palette table; this plugin turns it into highlights. It
does not depend on any other colorscheme.

## Requirements

- Neovim >= 0.9.0
- `termguicolors` support (enabled by the colorscheme)

## Installation

[lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{
  "NeanderTeam/hueman.nvim", -- or: dir = "~/Projects/NeovimPlugins/hueman.nvim"
  lazy = false,
  priority = 1000,
  config = function()
    require("hueman").setup()
    vim.cmd.colorscheme("hueman")
  end,
}
```

## Generating the palette

Add this target to your hueman config and run `hueman set <palette>`:

```yaml
targets:
  nvim_hueman:
    template: nvim_hueman_palette.lua.j2
    palette_key: kitty
    mode: overwrite
    outputs: ["~/.config/nvim/lua/hueman_palette.lua"]
    skip_unless_path_exists: "~/.config/nvim"
```

The module is read again on every load, so `:colorscheme hueman` picks up a new
palette without restarting Neovim.

The palette is taken from, in order: the `palette` option, the
`palette_module` module, and a built-in Tokyonight fallback. Missing keys are
filled from the fallback. A broken generated file or an invalid color raises a
warning and uses the fallback.

`background` follows the palette, so `:set background=...` does not switch
variants: pick a light or dark palette with `hueman set` instead.

## Options

Defaults:

```lua
require("hueman").setup({
  palette = nil, -- palette table, skips the module lookup
  palette_module = "hueman_palette",
  transparent = false,
  terminal_colors = true,
  styles = {
    comments = { italic = true, bold = true },
    keywords = {},
    functions = {},
    variables = {},
  },
  overrides = {}, -- or function(palette) return { ... } end
})
```

Each entry in `styles` replaces the default as a whole. An override is merged
into the default group, unless either of them is a link.

```lua
overrides = function(p)
  return { LineNr = { fg = p.muted } }
end
```

Palette keys: `bg`, `bg_alt`, `bg_float`, `selection`, `border`, `fg`,
`fg_dim`, `muted`, `cursor`, `cursor_text`, `search_bg`, `search_fg`,
`search_current_bg`, `search_current_fg`, `url`, `float_border`, the eight ANSI colors (`black`,
`red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`) and their
`bright_` variants.

## Lualine

```lua
require("lualine").setup({ options = { theme = "hueman" } })
```

## Tests

```sh
nvim --clean --headless -l tests/colorscheme_spec.lua
```
