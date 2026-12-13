local hueman = require("hueman")
local p = hueman.palette or require("hueman.palette").resolve(hueman.options)
local bg = hueman.options.transparent and "NONE" or p.bg

local function mode(color, fg)
	return {
		a = { fg = fg or p.bg, bg = color, gui = "bold" },
		b = { fg = p.fg, bg = p.bg_float },
		c = { fg = p.fg, bg = bg },
	}
end

return {
	normal = mode(p.bg, p.fg),
	insert = mode(p.bright_red),
	visual = mode(p.bright_yellow),
	replace = mode(p.blue),
	command = mode(p.cyan),
	terminal = mode(p.green),
	inactive = {
		a = { fg = p.muted, bg = p.bg_alt },
		b = { fg = p.muted, bg = p.bg_alt },
		c = { fg = p.muted, bg = p.bg_alt },
	},
}
