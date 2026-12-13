local M = {}

local defaults = {
	palette = nil, -- palette table; skips the module lookup
	palette_module = "hueman_palette",
	transparent = false,
	terminal_colors = true,
	styles = {
		comments = { italic = true, bold = true },
		keywords = {},
		functions = {},
		variables = {},
	},
	overrides = {}, -- table, or function(palette) returning a table
}

local ANSI = { "black", "red", "green", "yellow", "blue", "magenta", "cyan", "white" }

M.options = vim.deepcopy(defaults)
M.palette = nil -- palette used by the last load

function M.setup(opts)
	opts = opts or {}
	local options = vim.deepcopy(defaults)
	for key, value in pairs(opts) do
		if key ~= "styles" then
			options[key] = value
		end
	end
	-- Each style is replaced as a whole, so defaults can be turned off.
	for key, value in pairs(opts.styles or {}) do
		options.styles[key] = value
	end
	M.options = options
end

local function is_light(hex)
	local function linear(offset)
		local c = tonumber(hex:sub(offset, offset + 1), 16) / 255
		return c <= 0.03928 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
	end
	-- Same threshold as hueman's `is_dark` filter.
	return 0.2126 * linear(2) + 0.7152 * linear(4) + 0.0722 * linear(6) > 0.45
end

local function set_terminal_colors(palette)
	for i, name in ipairs(ANSI) do
		vim.g["terminal_color_" .. (i - 1)] = palette[name]
		vim.g["terminal_color_" .. (i + 7)] = palette["bright_" .. name]
	end
end

function M.load()
	local options = M.options
	local palette = require("hueman.palette").resolve(options)
	M.palette = palette

	-- With colors_name set, changing 'background' would reload recursively.
	vim.g.colors_name = nil
	vim.cmd("highlight clear")
	if vim.fn.exists("syntax_on") == 1 then
		vim.cmd("syntax reset")
	end
	vim.o.termguicolors = true
	vim.o.background = is_light(palette.bg) and "light" or "dark"
	vim.g.colors_name = "hueman"

	for group, spec in pairs(require("hueman.highlights").get(palette, options)) do
		vim.api.nvim_set_hl(0, group, spec)
	end

	if options.terminal_colors then
		set_terminal_colors(palette)
	end

	-- lualine re-requires its theme on ColorScheme; drop the stale one.
	package.loaded["lualine.themes.hueman"] = nil
end

return M
