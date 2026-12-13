-- Palette resolution: built-in fallback, generated module and validation.
local M = {}

-- Tokyonight, used when hueman has not generated a palette yet.
M.fallback = {
	bg = "#1a1b2e",
	bg_alt = "#15161e",
	bg_float = "#24283b",
	selection = "#414868",
	border = "#24283b",
	fg = "#c0caf5",
	fg_dim = "#545c7e",
	muted = "#414868",
	cursor = "#c0caf5",
	cursor_text = "#1a1b2e",
	search_bg = "#e0af68",
	search_fg = "#1a1b2e",
	search_current_bg = "#bb9af7",
	search_current_fg = "#1a1b2e",
	url = "#7dcfff",
	float_border = "#7aa2f7",

	black = "#15161e",
	red = "#f7768e",
	green = "#9ece6a",
	yellow = "#e0af68",
	blue = "#7aa2f7",
	magenta = "#bb9af7",
	cyan = "#7dcfff",
	white = "#a9b1d6",

	bright_black = "#414868",
	bright_red = "#ff9e9e",
	bright_green = "#9ece6a",
	bright_yellow = "#ff9e64",
	bright_blue = "#7aa2f7",
	bright_magenta = "#bb9af7",
	bright_cyan = "#7dcfff",
	bright_white = "#c0caf5",
}

local function warn(message)
	vim.notify("hueman: " .. message, vim.log.levels.WARN)
end

-- Always re-reads the module so a fresh `hueman set` is picked up.
local function read_module(name)
	package.loaded[name] = nil
	local ok, result = pcall(require, name)
	package.loaded[name] = nil

	if not ok then
		-- A module that was never generated is not an error.
		if not tostring(result):find("module '" .. name .. "' not found", 1, true) then
			warn(("could not load palette module '%s': %s"):format(name, result))
		end
		return nil
	end
	if type(result) ~= "table" then
		warn(("palette module '%s' did not return a table"):format(name))
		return nil
	end
	return result
end

-- Merges `source` over the fallback, rejecting anything that is not #rrggbb.
function M.validate(source)
	local palette = vim.deepcopy(M.fallback)
	local invalid = {}

	for key in pairs(M.fallback) do
		local value = source[key]
		if type(value) == "string" and value:match("^#%x%x%x%x%x%x$") then
			palette[key] = value
		elseif value ~= nil then
			table.insert(invalid, key)
		end
	end

	if #invalid > 0 then
		table.sort(invalid)
		warn("invalid palette colors, using the fallback for: " .. table.concat(invalid, ", "))
	end
	return palette
end

function M.resolve(opts)
	local source = opts.palette or read_module(opts.palette_module or "hueman_palette")
	return M.validate(source or {})
end

return M
