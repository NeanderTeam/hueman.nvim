-- Run from the plugin root:
--   nvim --clean --headless --cmd "set rtp^=." -l tests/colorscheme_spec.lua
vim.opt.rtp:prepend(vim.fn.getcwd())

local warnings = {}
vim.notify = function(msg, level)
	if level == vim.log.levels.WARN then
		table.insert(warnings, msg)
	end
end

local scratch = vim.fn.tempname()
vim.fn.mkdir(scratch .. "/lua", "p")
vim.opt.rtp:prepend(scratch)

local function write_module(name, source)
	vim.fn.writefile(vim.split(source, "\n"), scratch .. "/lua/" .. name .. ".lua")
end

local function hl(name)
	return vim.api.nvim_get_hl(0, { name = name, link = false })
end

local function hex(value)
	return value and string.format("#%06x", value) or nil
end

local function load(opts)
	warnings = {}
	require("hueman").setup(opts)
	vim.cmd.colorscheme("hueman")
end

local fallback = require("hueman.palette").fallback

-- Built-in fallback when no generated module exists.
load({})
assert(vim.g.colors_name == "hueman", "colors_name not set")
assert(hex(hl("Normal").bg) == fallback.bg, "fallback bg")
assert(hex(hl("Normal").fg) == fallback.fg, "fallback fg")
assert(vim.o.background == "dark", "fallback is dark")
assert(vim.g.terminal_color_1 == fallback.red, "terminal color 1")
assert(vim.g.terminal_color_15 == fallback.bright_white, "terminal color 15")
assert(#warnings == 0, "missing module must not warn: " .. vim.inspect(warnings))

-- The generated module is re-read on every :colorscheme.
write_module("hueman_palette", 'return { bg = "#101010", red = "#aa0000" }')
load({})
assert(hex(hl("Normal").bg) == "#101010", "generated bg")
assert(hex(hl("Normal").fg) == fallback.fg, "missing keys merge over the fallback")
assert(hex(hl("Keyword").fg) == "#aa0000", "keyword uses red")
write_module("hueman_palette", 'return { bg = "#fafafa", fg = "#222222" }')
vim.cmd.colorscheme("hueman")
assert(hex(hl("Normal").bg) == "#fafafa", "palette module was cached")
assert(vim.o.background == "light", "light background")
assert(vim.g.colors_name == "hueman", "colors_name lost after background switch")

-- Broken generated files warn and fall back.
for label, source in pairs({
	syntax = "return {",
	not_a_table = "return 42",
	runtime = 'error("boom")',
}) do
	write_module("hueman_palette", source)
	load({})
	assert(hex(hl("Normal").bg) == fallback.bg, label .. ": fallback not applied")
	assert(#warnings == 1, label .. ": expected one warning, got " .. vim.inspect(warnings))
end

-- Invalid values warn and are replaced key by key.
write_module("hueman_palette", 'return { bg = "", fg = "#123456" }')
load({})
assert(hex(hl("Normal").bg) == fallback.bg, "invalid value replaced")
assert(hex(hl("Normal").fg) == "#123456", "valid value kept")
assert(#warnings == 1 and warnings[1]:find("bg", 1, true), "invalid key reported")

-- opts.palette wins over the module; palette_module is configurable.
load({ palette = { bg = "#222222" } })
assert(hex(hl("Normal").bg) == "#222222", "opts.palette")
write_module("other_palette", 'return { bg = "#333333" }')
load({ palette_module = "other_palette" })
assert(hex(hl("Normal").bg) == "#333333", "opts.palette_module")

-- Transparent, styles, overrides, terminal_colors.
load({
	palette = {},
	transparent = true,
	styles = { comments = { italic = true }, keywords = { bold = true } },
	overrides = { CursorLine = { bg = "#444444" }, Function = { link = "String" } },
})
assert(hl("Normal").bg == nil, "transparent Normal")
assert(hl("NvimTreeNormal").bg == nil, "transparent NvimTreeNormal")
assert(hl("Comment").italic and not hl("Comment").bold, "comment style replaced")
assert(hl("Keyword").bold, "keyword style")
assert(hex(hl("CursorLine").bg) == "#444444", "table override")
assert(hex(hl("Function").fg) == fallback.green, "link override")

load({ palette = {}, overrides = function(p) return { Normal = { fg = p.red } } end })
assert(hex(hl("Normal").fg) == fallback.red, "function override")
assert(hex(hl("Normal").bg) == fallback.bg, "override merges with the default")

vim.g.terminal_color_1 = nil
load({ palette = {}, terminal_colors = false })
assert(vim.g.terminal_color_1 == nil, "terminal_colors = false")

-- Every highlight area is covered.
load({ palette = {} })
for _, group in ipairs({
	"CursorLine", "Visual", "Pmenu", "WinSeparator", "Search", "Comment", "String",
	"@variable", "@keyword", "@function", "@markup.heading", "@lsp.type.parameter",
	"DiagnosticError", "DiagnosticVirtualTextWarn", "DiagnosticUnderlineHint",
	"DiffAdd", "GitSignsAdd", "TelescopeBorder", "NvimTreeNormal", "CmpItemKind",
	"WhichKey", "StatusLine", "WinBar",
}) do
	assert(next(hl(group)) ~= nil, "undefined group: " .. group)
end

-- Search, link and float border colors have their own palette keys.
load({
	palette = {
		search_bg = "#110000",
		search_fg = "#220000",
		search_current_bg = "#330000",
		search_current_fg = "#440000",
		url = "#550000",
		float_border = "#660000",
	},
})
assert(hex(hl("Search").bg) == "#110000" and hex(hl("Search").fg) == "#220000", "Search")
for _, group in ipairs({ "IncSearch", "CurSearch" }) do
	assert(hex(hl(group).bg) == "#330000" and hex(hl(group).fg) == "#440000", group)
end
for _, group in ipairs({ "@markup.link", "@markup.link.url", "@string.special.url" }) do
	assert(hex(hl(group).fg) == "#550000", group)
end
assert(hex(hl("FloatBorder").fg) == "#660000", "FloatBorder")

-- The cursor line stands out above the background, not below it.
load({ palette = { bg = "#111212", bg_alt = "#090a0a", bg_float = "#242522" } })
for _, group in ipairs({ "CursorLine", "CursorColumn" }) do
	assert(hex(hl(group).bg) == "#242522", group)
end

-- Lualine theme follows the loaded palette.
load({ palette = { blue = "#0000ff" } })
local theme = require("lualine.themes.hueman")
for _, mode in ipairs({ "normal", "insert", "visual", "replace", "command", "inactive" }) do
	for _, section in ipairs({ "a", "b", "c" }) do
		assert(theme[mode][section].fg and theme[mode][section].bg, mode .. "." .. section)
	end
end
assert(theme.replace.a.bg == "#0000ff", "lualine uses the loaded palette")
load({ palette = { blue = "#00ff00" } })
assert(require("lualine.themes.hueman").replace.a.bg == "#00ff00", "lualine theme is stale")

print("ok colorscheme_spec")
