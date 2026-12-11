-- mono: monochrome colorscheme built on the terminal's own 16-color palette.
-- Hierarchy comes from font weight/style; color only where meaning needs it.

vim.cmd('highlight clear')
vim.g.colors_name = 'mono'
vim.o.termguicolors = false -- use the terminal palette (Ghostty theme)

local set = function(group, spec) vim.api.nvim_set_hl(0, group, spec) end

-- Wipe every non-link group so nothing from the default scheme leaks through.
-- Links stay, so treesitter/LSP/plugin groups fall back to the base groups below.
for name, spec in pairs(vim.api.nvim_get_hl(0, {})) do
	if not spec.link then set(name, {}) end
end

-- Terminal palette indices
local red, green, yellow, grey = 1, 2, 3, 8
-- Accent: 256-color Claude orange (#d7875f, nearest to the CLI logo's #d77757), kept separate from ANSI yellow (warnings/changes).
-- vim.g.mono_accent overrides it (set by the Claude Code mode sync in init.lua).
local claude_orange = 173
local accent = vim.g.mono_accent or claude_orange

local bold = { bold = true }
local italic = { italic = true }
local reverse = { reverse = true }

local groups = {
	-- Syntax
	Comment = { ctermfg = grey, cterm = italic },
	-- Accent: literals and constants (all link to Constant, so one group sets the accent)
	Constant = { ctermfg = accent },
	String = { link = 'Constant' },
	Character = { link = 'Constant' },
	Number = { link = 'Constant' },
	Float = { link = 'Constant' },
	Boolean = { link = 'Constant' },
	['@constant'] = { link = 'Constant' },
	['@constant.builtin'] = { link = 'Constant' },
	['@lsp.type.enumMember'] = { link = 'Constant' },

	Keyword = { cterm = bold },
	Statement = { cterm = bold },
	Conditional = { cterm = bold },
	Repeat = { cterm = bold },
	Exception = { cterm = bold },
	Include = { cterm = bold },
	PreProc = { cterm = bold },
	StorageClass = { cterm = bold },
	Structure = { cterm = bold },
	Typedef = { cterm = bold },
	Title = { cterm = bold },
	Directory = { cterm = bold },
	Todo = { cterm = { bold = true, reverse = true } },
	Underlined = { cterm = { underline = true } },
	Error = { ctermfg = red },

	-- Editor UI
	LineNr = { ctermfg = grey },
	CursorLineNr = { cterm = bold },
	SignColumn = {},
	NonText = { ctermfg = grey },
	Whitespace = { ctermfg = grey },
	EndOfBuffer = { ctermfg = grey },
	WinSeparator = { ctermfg = grey },
	FloatBorder = { ctermfg = grey },
	-- Same look as the vertical split border; drawn as ─ via fillchars stl/stlnc (init.lua)
	StatusLine = { link = 'WinSeparator' },
	StatusLineNC = { link = 'WinSeparator' },
	TabLine = { cterm = reverse },
	TabLineSel = { cterm = bold },
	TabLineFill = { cterm = reverse },
	-- Approximates Rex's mouse-selection color (dark teal). 23 = #005f5f.
	Visual = { ctermbg = 23 },
	Search = { cterm = reverse },
	CurSearch = { cterm = { reverse = true, bold = true } },
	IncSearch = { cterm = { reverse = true, bold = true } },
	MatchParen = { cterm = { bold = true, underline = true } },
	Pmenu = { ctermbg = grey },
	PmenuSel = { cterm = { reverse = true, bold = true } },
	PmenuThumb = { cterm = reverse },
	WildMenu = { cterm = { reverse = true, bold = true } },
	Folded = { ctermfg = grey, cterm = italic },
	ModeMsg = { cterm = bold },
	MoreMsg = { cterm = bold },
	Question = { cterm = bold },
	ErrorMsg = { ctermfg = red, cterm = bold },
	WarningMsg = { ctermfg = yellow },
	SpellBad = { cterm = { undercurl = true } },
	SpellCap = { cterm = { undercurl = true } },

	-- Diagnostics
	DiagnosticError = { ctermfg = red },
	DiagnosticWarn = { ctermfg = yellow },
	DiagnosticInfo = { ctermfg = grey },
	DiagnosticHint = { ctermfg = grey },
	DiagnosticOk = { ctermfg = green },
	DiagnosticUnderlineError = { cterm = { undercurl = true } },
	DiagnosticUnderlineWarn = { cterm = { undercurl = true } },
	DiagnosticUnderlineInfo = { cterm = { underline = true } },
	DiagnosticUnderlineHint = { cterm = { underline = true } },
	DiagnosticUnnecessary = { ctermfg = grey },
	DiagnosticDeprecated = { cterm = { strikethrough = true } },

	-- Diffs
	Added = { ctermfg = green },
	Removed = { ctermfg = red },
	Changed = { ctermfg = yellow },
	DiffAdd = { ctermfg = green },
	DiffDelete = { ctermfg = red },
	DiffChange = {},
	DiffText = { ctermfg = yellow, cterm = bold },
	diffAdded = { link = 'Added' },
	diffRemoved = { link = 'Removed' },
	diffChanged = { link = 'Changed' },
	MiniDiffSignAdd = { link = 'Added' },
	MiniDiffSignDelete = { link = 'Removed' },
	MiniDiffSignChange = { link = 'Changed' },
}

for group, spec in pairs(groups) do set(group, spec) end
