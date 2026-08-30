require("vim._core.ui2").enable()

-- Disable unused built-in plugins
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.loaded_tohtml = 1
vim.g.loaded_tutor = 1
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.opt.ttimeoutlen = 0

local opt = vim.opt
local g = vim.g

-- opt.cmdheight = 0

-- Leader keys
g.mapleader = " "
g.maplocalleader = "\\"

opt.title = true

opt.backup = false

opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "cursor"

opt.inccommand = "split"
opt.breakindent = true
opt.linebreak = true
-- UI: line numbers
opt.number = true
opt.relativenumber = true

-- Enable cursor line
opt.cursorline = true
opt.backspace = { "start", "eol", "indent" }

-- Indentation
opt.tabstop = 4 -- number of spaces a <Tab> counts for
opt.shiftwidth = 4 -- number of spaces used for each step of (auto)indent
opt.expandtab = true -- convert tabs to spaces
opt.smarttab = true -- makes tab use shiftwidth instead of tabstop in new line

opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- whitespace
opt.list = false
-- opt.listchars = "eol:.,tab:>-,trail:~,extends:>,precedes:<"

opt.swapfile = false

-- Searching
opt.ignorecase = true -- case-insensitive search by default
opt.smartcase = true -- but case-sensitive if uppercase is used in search

-- Clipboard
opt.clipboard = "unnamedplus" -- sync with system clipboard

-- Statusline & Display
opt.laststatus = 3 -- global statusline
opt.wrap = false -- disable line wrapping
opt.termguicolors = true -- enable 24-bit colors
opt.fillchars:append({ fold = " " })
-- Blank out every window-divider glyph. Combined with `WinSeparator` having no
-- background (see plugins/colorscheme.lua), the divider becomes an unpainted
-- 1-cell gap, i.e. transparent. `horiz*` matter because laststatus=3 means
-- horizontal splits are divided by WinSeparator, not by a statusline.
-- opt.fillchars:append({
-- 	vert = " ",
-- 	vertleft = " ",
-- 	vertright = " ",
-- 	horiz = " ",
-- 	horizup = " ",
-- 	horizdown = " ",
-- 	verthoriz = " ",
-- })

-- Scrolling & Signs
opt.scrolloff = 5 -- keep 5 lines visible above/below cursor
opt.signcolumn = "yes" -- always show sign column (avoid text shift)

-- Performance
opt.updatetime = 150 -- faster completion & diagnostic updates
opt.timeoutlen = 400

local undodir = vim.fn.stdpath("state") .. "/undo"
vim.fn.mkdir(undodir, "p") -- make sure it exists
vim.opt.showmode = false
opt.undodir = undodir
opt.undofile = true -- enable persistent undo
opt.hlsearch = true
opt.incsearch = true
opt.confirm = true -- prompt to save instead of erroring on unsaved quit
opt.jumpoptions = "view"
-- Persist cursor, scroll and fold state per file in view files. Deliberately
-- NOT curdir/options/localoptions: those change cwd and override buffer-local
-- config on load, which is a separate class of view bugs.
opt.viewoptions = "cursor,folds"

-- Neovim 0.10+ quality-of-life
opt.smoothscroll = true -- smooth <C-d>/<C-u> scrolling
opt.virtualedit = "block" -- free block-select past end of line
opt.conceallevel = 2 -- hide markup in markdown/org (render-markdown.nvim needs this)
opt.pumblend = 10 -- slight transparency on completion popup
-- opt.winblend = 10 -- slight transparency on floating windows

local icons = require("utils.icons")
vim.diagnostic.config({
	-- virtual text on by default, virtual lines off; toggle each
	-- independently: <leader>ux (text), <leader>uX (lines)
	virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
	virtual_lines = false,
	signs = {
		text = {

			[vim.diagnostic.severity.ERROR] = icons.diagnostics.error,
			[vim.diagnostic.severity.WARN] = icons.diagnostics.warn,
			[vim.diagnostic.severity.INFO] = icons.diagnostics.info,
			[vim.diagnostic.severity.HINT] = icons.diagnostics.hint,
		},
	},
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = { border = "none" },
})

vim.filetype.add({
	extension = { mdx = "markdown.mdx" },
	filename = {
		["docker-compose.yml"] = "yaml.docker-compose",
		["docker-compose.yaml"] = "yaml.docker-compose",
		[".gitlab-ci.yml"] = "yaml.gitlab",
	},
	pattern = {
		[".*helm.*values.*%.ya?ml"] = "yaml.helm-values",
	},
})
