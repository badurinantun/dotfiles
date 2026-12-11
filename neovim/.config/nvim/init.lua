-- [[ OPTIONS ]]

-- Set <space> as the leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Hide number
vim.opt.number = false

-- Show ruler
vim.opt.ruler = true

-- Show mode
vim.opt.showmode = true

-- Sync clipboard between OS and Neovim
vim.opt.clipboard = 'unnamedplus'

-- Decrease update time
vim.opt.updatetime = 250

-- Set scroll buffer when going up and down
vim.opt.scrolloff = 10

-- Make cursor block
vim.opt.guicursor = ''

-- Always show signcolumn
vim.opt.signcolumn = 'yes'

-- Hightlight search
vim.opt.hlsearch = true

-- Wildmenu
vim.opt.wildoptions = 'fuzzy'

-- Hidden
vim.opt.hidden = true

-- Disable mouse
vim.opt.mouse = ''

-- Tabs
vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4

-- Completion menu: show on demand, don't auto-insert, fuzzy match
vim.opt.completeopt = { 'menuone', 'noselect', 'popup', 'fuzzy' }

-- Borders on floating windows (hover, signature help)
vim.opt.winborder = 'single'

--[[ THEME ]]

-- colors/mono.lua: terminal palette, weight over hue
vim.cmd.colorscheme('mono')

--[[ KEYMAPS ]]

-- Clear search highlights
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

--[[ PLUGINS ]]

-- Update with :lua vim.pack.update()
vim.pack.add({
	'https://github.com/nvim-mini/mini.nvim',
	'https://github.com/stevearc/oil.nvim',
	'https://github.com/nvim-lua/plenary.nvim', -- required by neogit
	'https://github.com/NeogitOrg/neogit',
	'https://github.com/coder/claudecode.nvim',
})

-- mini.nvim
require('mini.ai').setup()
require('mini.bracketed').setup()
require('mini.surround').setup()
require('mini.pairs').setup()
require('mini.diff').setup({
	view = { style = 'sign', signs = { add = '+', change = '~', delete = '-' } },
})
require('mini.pick').setup()
vim.ui.select = require('mini.pick').ui_select

vim.keymap.set('n', '<leader>f', '<cmd>Pick files<CR>', { desc = 'Pick files' })
vim.keymap.set('n', '<leader>/', '<cmd>Pick grep_live<CR>', { desc = 'Pick grep' })
vim.keymap.set('n', '<leader>b', '<cmd>Pick buffers<CR>', { desc = 'Pick buffers' })
vim.keymap.set('n', '<leader>h', '<cmd>Pick help<CR>', { desc = 'Pick help' })
vim.keymap.set('n', "<leader>'", '<cmd>Pick resume<CR>', { desc = 'Resume last pick' })

-- Key hints (which-key style): popup after a trigger key + short delay
local miniclue = require('mini.clue')
miniclue.setup({
	triggers = {
		{ mode = 'n', keys = '<Leader>' },
		{ mode = 'x', keys = '<Leader>' },
		{ mode = 'n', keys = 'g' },
		{ mode = 'x', keys = 'g' },
		{ mode = 'n', keys = '[' },
		{ mode = 'n', keys = ']' },
		{ mode = 'n', keys = 's' }, -- mini.surround
		{ mode = 'x', keys = 's' },
		{ mode = 'n', keys = "'" },
		{ mode = 'n', keys = '`' },
		{ mode = 'n', keys = '"' },
		{ mode = 'x', keys = '"' },
		{ mode = 'i', keys = '<C-r>' },
		{ mode = 'c', keys = '<C-r>' },
		{ mode = 'n', keys = '<C-w>' },
		{ mode = 'n', keys = 'z' },
		{ mode = 'x', keys = 'z' },
	},
	clues = {
		miniclue.gen_clues.builtin_completion(),
		miniclue.gen_clues.g(),
		miniclue.gen_clues.marks(),
		miniclue.gen_clues.registers(),
		miniclue.gen_clues.windows(),
		miniclue.gen_clues.z(),
		{ mode = 'n', keys = '<Leader>a', desc = '+Claude' },
		{ mode = 'x', keys = '<Leader>a', desc = '+Claude' },
	},
	window = { delay = 300 },
})

-- oil.nvim
require('oil').setup()
vim.keymap.set('n', '-', '<cmd>Oil<CR>', { desc = 'Open parent directory' })

-- neogit
require('neogit').setup()
vim.keymap.set('n', '<leader>g', '<cmd>Neogit<CR>', { desc = 'Neogit' })

-- claudecode.nvim: Claude Code in a right split, linked via /ide
-- (selection, open file, diagnostics, and diffs for edits in default mode)
require('claudecode').setup({
	terminal = { provider = 'native', split_side = 'right', split_width_percentage = 0.4 },
})
vim.keymap.set('n', '<leader>ac', '<cmd>ClaudeCode<CR>', { desc = 'Toggle Claude' })
vim.keymap.set('t', '<C-.>', '<cmd>ClaudeCode<CR>', { desc = 'Hide Claude' })
vim.keymap.set('n', '<leader>an', '<cmd>ClaudeCodeClose<CR><cmd>ClaudeCodeOpen<CR>', { desc = 'New Claude session' })
vim.keymap.set('x', '<leader>as', '<cmd>ClaudeCodeSend<CR>', { desc = 'Send selection to Claude' })
vim.keymap.set('n', '<leader>ab', '<cmd>ClaudeCodeAdd %<CR>', { desc = 'Add file to Claude' })
vim.keymap.set('n', '<leader>aa', '<cmd>ClaudeCodeDiffAccept<CR>', { desc = 'Accept diff' })
vim.keymap.set('n', '<leader>ad', '<cmd>ClaudeCodeDiffDeny<CR>', { desc = 'Reject diff' })

-- Claude mode -> mono accent: read the mode indicator at the bottom of the
-- Claude terminal and recolor the accent to match the CLI's own color.
-- Manual (default) mode keeps mono's Claude orange.
local claude_mode_colors = {
	{ 'plan mode on', 73 },
	{ 'accept edits on', 147 },
	{ 'auto mode on', 173 },
	{ 'bypass permissions on', 204 },
}

local function set_accent(color)
	if vim.g.mono_accent == color then return end
	vim.g.mono_accent = color
	if vim.g.colors_name == 'mono' then
		vim.api.nvim_set_hl(0, 'Constant', { ctermfg = color or 173 })
	end
end

local function scan_claude_mode(buf)
	local count = vim.api.nvim_buf_line_count(buf)
	local lines = vim.api.nvim_buf_get_lines(buf, math.max(0, count - 80), count, false)
	-- Skip blank rows below the output, then check the last 12 lines (the footer)
	local last = #lines
	while last > 0 and lines[last]:match('^%s*$') do last = last - 1 end
	for i = last, math.max(1, last - 11), -1 do
		local line = lines[i]
		-- Only the footer indicator, which starts with ⏵⏵ or ⏸
		if line:match('^%s*\u{23F5}') or line:match('^%s*\u{23F8}') then
			for _, m in ipairs(claude_mode_colors) do
				if line:find(m[1], 1, true) then return set_accent(m[2]) end
			end
		end
	end
	set_accent(nil)
end

vim.api.nvim_create_autocmd('TermOpen', {
	callback = function(ev)
		if not vim.api.nvim_buf_get_name(ev.buf):match('claude') then return end
		local timer = assert(vim.uv.new_timer())
		vim.api.nvim_buf_attach(ev.buf, false, {
			-- Throttle, not debounce: Claude's spinner redraws constantly while working
			on_lines = function()
				if timer:is_active() then return end
				timer:start(100, 0, vim.schedule_wrap(function()
					if vim.api.nvim_buf_is_valid(ev.buf) then scan_claude_mode(ev.buf) end
				end))
			end,
			on_detach = function()
				timer:close()
				vim.schedule(function() set_accent(nil) end)
			end,
		})
		vim.api.nvim_create_autocmd('TermClose', {
			buffer = ev.buf,
			once = true,
			callback = function() set_accent(nil) end,
		})
	end,
})

--[[ LSP ]]
-- Servers are installed outside Neovim (brew / pnpm).
-- Built-in defaults: K hover, grn rename, gra code action, grr references,
-- gri implementation, gO symbols, <C-s> signature help, [d ]d diagnostics.

vim.lsp.config('lua_ls', {
	cmd = { 'lua-language-server' },
	filetypes = { 'lua' },
	root_markers = { '.luarc.json', '.luarc.jsonc', '.stylua.toml', 'stylua.toml', '.git' },
	settings = {
		Lua = {
			runtime = { version = 'LuaJIT' },
			-- Know about the `vim` API when editing this config
			workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
		},
	},
})

vim.lsp.config('ts_ls', {
	cmd = { 'typescript-language-server', '--stdio' },
	filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
	root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' },
})

vim.lsp.config('tailwindcss', {
	cmd = { 'tailwindcss-language-server', '--stdio' },
	filetypes = { 'html', 'css', 'javascriptreact', 'typescriptreact' },
	root_markers = {
		'tailwind.config.js', 'tailwind.config.ts', 'tailwind.config.mjs', 'tailwind.config.cjs',
		'postcss.config.js', 'postcss.config.mjs', 'package.json', '.git',
	},
	settings = {
		tailwindCSS = {
			validate = true,
			classAttributes = { 'class', 'className', 'classList' },
		},
	},
})

vim.lsp.enable({ 'lua_ls', 'ts_ls', 'tailwindcss' })

vim.diagnostic.config({
	virtual_text = true,
	severity_sort = true,
})

vim.api.nvim_create_autocmd('LspAttach', {
	callback = function(ev)
		local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))

		-- Built-in completion; <C-y> accepts, <C-n>/<C-p> move
		if client:supports_method('textDocument/completion') then
			vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
		end

		vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = ev.buf, desc = 'Go to definition' })
	end,
})

-- Highlight UPPER_CASE readonly variables (const MAX_SIZE) as constants
vim.api.nvim_create_autocmd('LspTokenUpdate', {
	callback = function(ev)
		local token = ev.data.token
		if token.type ~= 'variable' or not token.modifiers.readonly then return end
		local text = vim.api.nvim_buf_get_text(ev.buf, token.line, token.start_col, token.line, token.end_col, {})[1]
		if text and text:match('^[A-Z][A-Z0-9_]*$') and #text > 1 then
			vim.lsp.semantic_tokens.highlight_token(token, ev.buf, ev.data.client_id, 'Constant')
		end
	end,
})
