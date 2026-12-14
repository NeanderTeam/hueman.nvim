local M = {}

local NONE = "NONE"

-- Mixes `color` into `base`; `alpha` is the weight of `color`.
local function blend(color, base, alpha)
	local out = "#"
	for offset = 2, 6, 2 do
		local c = tonumber(color:sub(offset, offset + 1), 16)
		local b = tonumber(base:sub(offset, offset + 1), 16)
		out = out .. string.format("%02x", math.floor(c * alpha + b * (1 - alpha) + 0.5))
	end
	return out
end

local function editor(p, bg)
	return {
		Normal = { fg = p.fg, bg = bg },
		NormalNC = { fg = p.fg, bg = bg },
		NormalFloat = { fg = p.fg, bg = p.bg_float },
		FloatBorder = { fg = p.float_border, bg = p.bg_float },
		FloatTitle = { fg = p.blue, bg = p.bg_float, bold = true },
		Cursor = { fg = p.cursor_text, bg = p.cursor },
		lCursor = { link = "Cursor" },
		TermCursor = { link = "Cursor" },
		CursorLine = { bg = p.bg_float },
		CursorColumn = { bg = p.bg_float },
		ColorColumn = { bg = p.bg_alt },
		CursorLineNr = { fg = p.bright_yellow, bold = true },
		LineNr = { fg = p.blue },
		SignColumn = { fg = p.muted, bg = bg },
		FoldColumn = { fg = p.muted, bg = bg },
		Folded = { fg = p.muted, bg = p.bg_alt },
		EndOfBuffer = { fg = p.bg, bg = bg },
		Visual = { fg = p.fg, bg = p.selection, bold = true },
		VisualNOS = { link = "Visual" },
		Search = { fg = p.search_fg, bg = p.search_bg, bold = true },
		IncSearch = { fg = p.search_current_fg, bg = p.search_current_bg, bold = true },
		CurSearch = { link = "IncSearch" },
		Substitute = { link = "IncSearch" },
		MatchParen = { fg = p.bright_yellow, bold = true },
		NonText = { fg = p.muted },
		Whitespace = { fg = p.muted },
		SpecialKey = { fg = p.muted },
		Conceal = { fg = p.fg_dim },
		Directory = { fg = p.blue },
		Title = { fg = p.blue, bold = true },
		ErrorMsg = { fg = p.bright_red },
		WarningMsg = { fg = p.bright_yellow },
		ModeMsg = { fg = p.bright_yellow, bold = true },
		MoreMsg = { fg = p.blue },
		MsgArea = { fg = p.fg },
		Question = { fg = p.blue },
		QuickFixLine = { bg = p.selection, bold = true },
		WildMenu = { link = "PmenuSel" },
		Pmenu = { fg = p.fg, bg = p.bg_float },
		PmenuSel = { fg = p.bright_yellow, bg = p.selection },
		PmenuSbar = { bg = p.bg_alt },
		PmenuThumb = { bg = p.selection },
		PmenuMatch = { fg = p.blue, bold = true },
		VertSplit = { fg = p.border },
		WinSeparator = { fg = p.border },
		TabLine = { fg = p.fg_dim, bg = p.bg_float },
		TabLineSel = { fg = p.bg, bg = p.blue, bold = true },
		TabLineFill = { bg = p.bg_alt },
		SpellBad = { sp = p.bright_red, undercurl = true },
		SpellCap = { sp = p.bright_yellow, undercurl = true },
		SpellLocal = { sp = p.blue, undercurl = true },
		SpellRare = { sp = p.magenta, undercurl = true },

		-- statusline and winbar
		StatusLine = { fg = p.fg, bg = bg },
		StatusLineNC = { fg = p.muted, bg = p.bg_alt },
		WinBar = { fg = p.fg, bg = bg, bold = true },
		WinBarNC = { fg = p.muted, bg = bg == NONE and NONE or p.bg_alt },
	}
end

local function syntax(p, styles)
	local function styled(style, spec)
		return vim.tbl_extend("force", spec, style)
	end
	local keyword = styled(styles.keywords, { fg = p.red })
	local func = styled(styles.functions, { fg = p.blue })
	local variable = styled(styles.variables, { fg = p.yellow })

	return {
		Comment = styled(styles.comments, { fg = p.muted }),
		Constant = { fg = p.bright_yellow },
		String = { fg = p.green },
		Character = { link = "String" },
		Number = { fg = p.bright_yellow },
		Boolean = { link = "Number" },
		Float = { link = "Number" },
		Identifier = { fg = p.cyan },
		Function = func,
		Statement = keyword,
		Conditional = keyword,
		Repeat = keyword,
		Label = keyword,
		Keyword = keyword,
		Exception = keyword,
		Operator = { fg = p.fg_dim },
		PreProc = { fg = p.magenta },
		Include = { link = "PreProc" },
		Define = { link = "PreProc" },
		Macro = { link = "PreProc" },
		PreCondit = { link = "PreProc" },
		Type = { fg = p.bright_yellow },
		StorageClass = { link = "Type" },
		Structure = { link = "Type" },
		Typedef = { link = "Type" },
		Special = { fg = p.bright_blue },
		SpecialChar = { link = "Special" },
		Tag = { link = "Special" },
		Delimiter = { fg = p.fg_dim },
		SpecialComment = { link = "Special" },
		Debug = { link = "Special" },
		Underlined = { underline = true },
		Error = { fg = p.bright_red },
		Todo = { fg = p.bg, bg = p.blue, bold = true },

		-- treesitter
		["@variable"] = variable,
		["@variable.builtin"] = { fg = p.bright_red },
		["@variable.parameter"] = { fg = p.cyan },
		["@variable.member"] = { fg = p.blue },
		["@property"] = { link = "@variable.member" },
		["@constant"] = { link = "Constant" },
		["@constant.builtin"] = { fg = p.bright_red },
		["@constant.macro"] = { link = "Macro" },
		["@module"] = { fg = p.cyan },
		["@label"] = { link = "Label" },
		["@string"] = { link = "String" },
		["@string.documentation"] = { link = "Comment" },
		["@string.regexp"] = { fg = p.bright_yellow },
		["@string.escape"] = { fg = p.bright_yellow, bold = true },
		["@string.special"] = { link = "Special" },
		["@string.special.url"] = { fg = p.url, underline = true },
		["@character"] = { link = "Character" },
		["@boolean"] = { link = "Boolean" },
		["@number"] = { link = "Number" },
		["@number.float"] = { link = "Float" },
		["@type"] = { link = "Type" },
		["@type.builtin"] = { fg = p.bright_red },
		["@attribute"] = { link = "PreProc" },
		["@function"] = func,
		["@function.builtin"] = styled(styles.functions, { fg = p.bright_red }),
		["@function.call"] = { link = "@function" },
		["@function.macro"] = { link = "Macro" },
		["@function.method"] = { link = "@function" },
		["@function.method.call"] = { link = "@function" },
		["@constructor"] = { fg = p.bright_yellow },
		["@operator"] = { link = "Operator" },
		["@keyword"] = keyword,
		["@keyword.function"] = { link = "@keyword" },
		["@keyword.operator"] = { link = "@keyword" },
		["@keyword.import"] = { link = "PreProc" },
		["@keyword.return"] = { link = "@keyword" },
		["@keyword.conditional"] = { link = "@keyword" },
		["@keyword.repeat"] = { link = "@keyword" },
		["@keyword.exception"] = { link = "@keyword" },
		["@punctuation.delimiter"] = { link = "Delimiter" },
		["@punctuation.bracket"] = { link = "Delimiter" },
		["@punctuation.special"] = { link = "Special" },
		["@comment"] = { link = "Comment" },
		["@comment.error"] = { fg = p.bg, bg = p.bright_red },
		["@comment.warning"] = { fg = p.bg, bg = p.bright_yellow },
		["@comment.todo"] = { link = "Todo" },
		["@comment.note"] = { fg = p.bg, bg = p.cyan },
		["@tag"] = { fg = p.red },
		["@tag.attribute"] = { fg = p.yellow },
		["@tag.delimiter"] = { link = "Delimiter" },
		["@markup.heading"] = { link = "Title" },
		["@markup.strong"] = { bold = true },
		["@markup.italic"] = { italic = true },
		["@markup.strikethrough"] = { strikethrough = true },
		["@markup.underline"] = { underline = true },
		["@markup.quote"] = { fg = p.fg_dim, italic = true },
		["@markup.math"] = { fg = p.cyan },
		["@markup.link"] = { fg = p.url },
		["@markup.link.url"] = { link = "@string.special.url" },
		["@markup.raw"] = { fg = p.green },
		["@markup.list"] = { fg = p.red },
		["@diff.plus"] = { link = "Added" },
		["@diff.minus"] = { link = "Removed" },
		["@diff.delta"] = { link = "Changed" },

		-- LSP semantic tokens
		["@lsp.type.class"] = { link = "@type" },
		["@lsp.type.comment"] = { link = "@comment" },
		["@lsp.type.decorator"] = { link = "@attribute" },
		["@lsp.type.enum"] = { link = "@type" },
		["@lsp.type.enumMember"] = { link = "@constant" },
		["@lsp.type.function"] = { link = "@function" },
		["@lsp.type.interface"] = { link = "@type" },
		["@lsp.type.macro"] = { link = "@function.macro" },
		["@lsp.type.method"] = { link = "@function.method" },
		["@lsp.type.namespace"] = { link = "@module" },
		["@lsp.type.parameter"] = { link = "@variable.parameter" },
		["@lsp.type.property"] = { link = "@property" },
		["@lsp.type.struct"] = { link = "@type" },
		["@lsp.type.type"] = { link = "@type" },
		["@lsp.type.typeParameter"] = { link = "@type" },
		["@lsp.type.variable"] = {}, -- let treesitter decide
		["@lsp.mod.deprecated"] = { strikethrough = true },
		["@lsp.typemod.function.defaultLibrary"] = { link = "@function.builtin" },
		["@lsp.typemod.variable.defaultLibrary"] = { link = "@variable.builtin" },
		LspReferenceText = { bg = p.selection },
		LspReferenceRead = { link = "LspReferenceText" },
		LspReferenceWrite = { link = "LspReferenceText" },
		LspSignatureActiveParameter = { fg = p.bright_yellow, bold = true },
		LspInlayHint = { fg = p.muted, bg = p.bg_alt },
		LspCodeLens = { fg = p.muted },
	}
end

local function diagnostics(p)
	local groups = {
		DiagnosticOk = { fg = p.green },
		DiagnosticUnnecessary = { fg = p.muted },
		DiagnosticDeprecated = { sp = p.bright_red, strikethrough = true },
	}
	local colors = { Error = p.bright_red, Warn = p.bright_yellow, Info = p.blue, Hint = p.cyan }
	for severity, color in pairs(colors) do
		groups["Diagnostic" .. severity] = { fg = color }
		groups["DiagnosticSign" .. severity] = { fg = color }
		groups["DiagnosticFloating" .. severity] = { fg = color }
		groups["DiagnosticVirtualText" .. severity] = { fg = color, bg = p.bg_alt }
		groups["DiagnosticUnderline" .. severity] = { sp = color, undercurl = true }
	end
	return groups
end

local function diff(p)
	return {
		DiffAdd = { bg = blend(p.green, p.bg, 0.2) },
		DiffChange = { bg = blend(p.blue, p.bg, 0.15) },
		DiffDelete = { bg = blend(p.red, p.bg, 0.2) },
		DiffText = { bg = blend(p.blue, p.bg, 0.35) },
		Added = { fg = p.green },
		Changed = { fg = p.yellow },
		Removed = { fg = p.red },
		diffAdded = { link = "Added" },
		diffChanged = { link = "Changed" },
		diffRemoved = { link = "Removed" },
		GitSignsAdd = { fg = p.green },
		GitSignsChange = { fg = p.yellow },
		GitSignsDelete = { fg = p.red },
		GitSignsCurrentLineBlame = { fg = p.muted },
	}
end

local function plugins(p, bg)
	local groups = {
		TelescopeNormal = { fg = p.fg, bg = bg },
		TelescopeBorder = { fg = p.blue, bg = bg },
		TelescopeTitle = { fg = p.blue, bold = true },
		TelescopePromptPrefix = { fg = p.bright_yellow },
		TelescopeSelection = { bg = p.selection, bold = true },
		TelescopeSelectionCaret = { fg = p.bright_yellow, bg = p.selection },
		TelescopeMatching = { fg = p.bright_yellow, bold = true },

		NvimTreeNormal = { fg = p.fg, bg = bg },
		NvimTreeNormalNC = { fg = p.fg, bg = bg },
		NvimTreeWinSeparator = { fg = p.border, bg = bg },
		NvimTreeRootFolder = { fg = p.magenta, bold = true },
		NvimTreeFolderName = { fg = p.blue },
		NvimTreeFolderIcon = { fg = p.blue },
		NvimTreeOpenedFolderName = { fg = p.blue, bold = true },
		NvimTreeEmptyFolderName = { fg = p.fg_dim },
		NvimTreeIndentMarker = { fg = p.muted },
		NvimTreeSpecialFile = { fg = p.bright_yellow, underline = true },
		NvimTreeExecFile = { fg = p.green, bold = true },
		NvimTreeGitDirtyIcon = { fg = p.yellow },
		NvimTreeGitNewIcon = { fg = p.green },
		NvimTreeGitDeletedIcon = { fg = p.red },

		CmpItemAbbr = { fg = p.fg },
		CmpItemAbbrDeprecated = { fg = p.muted, strikethrough = true },
		CmpItemAbbrMatch = { fg = p.blue, bold = true },
		CmpItemAbbrMatchFuzzy = { link = "CmpItemAbbrMatch" },
		CmpItemKind = { fg = p.magenta },
		CmpItemMenu = { fg = p.fg_dim },

		WhichKey = { fg = p.cyan },
		WhichKeyGroup = { fg = p.magenta },
		WhichKeyDesc = { fg = p.fg },
		WhichKeySeparator = { fg = p.muted },
		WhichKeyValue = { fg = p.fg_dim },
		WhichKeyNormal = { link = "NormalFloat" },
		WhichKeyBorder = { link = "FloatBorder" },
	}
	local kinds = {
		Function = "Function", Method = "Function", Constructor = "@constructor",
		Variable = "@variable", Field = "@variable.member", Property = "@property",
		Keyword = "Keyword", Class = "Type", Interface = "Type", Struct = "Type",
		Enum = "Type", Module = "@module", Constant = "Constant", Text = "String",
		Snippet = "Special",
	}
	for kind, target in pairs(kinds) do
		groups["CmpItemKind" .. kind] = { link = target }
	end
	return groups
end

local function apply_overrides(groups, overrides, palette)
	if type(overrides) == "function" then
		overrides = overrides(palette)
	end
	for group, spec in pairs(overrides or {}) do
		local current = groups[group]
		-- A link would hide any other attribute, so never merge across links.
		if current and not current.link and not spec.link then
			groups[group] = vim.tbl_extend("force", current, spec)
		else
			groups[group] = spec
		end
	end
	return groups
end

function M.get(palette, options)
	local bg = options.transparent and NONE or palette.bg
	local groups = {}
	for _, section in ipairs({
		editor(palette, bg),
		syntax(palette, options.styles),
		diagnostics(palette),
		diff(palette),
		plugins(palette, bg),
	}) do
		for group, spec in pairs(section) do
			groups[group] = spec
		end
	end
	return apply_overrides(groups, options.overrides, palette)
end

return M
