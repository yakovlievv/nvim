-- All colorschemes, plus one shared layer of settings on top of them.
--
-- The point of this file: a theme should be swappable (<leader>sc ->
-- Snacks.picker.colorschemes) without losing any of the tweaks this config
-- depends on. So nothing theme-specific lives outside of it.
--
-- Three parts:
--   1. `prefs`     - the settings that are the same everywhere (transparency,
--                    italics, terminal colors). Each theme spec only maps these
--                    onto whatever option names it happens to use.
--   2. `palettes`  - per-theme adapters that normalise the theme's own colors
--                    into one set of semantic names (bg, panel, fg, dim, error,
--                    warn, info, hint, ok). Unknown themes fall back to reading
--                    the highlight groups they already define, so a new theme
--                    still gets a reasonable version of the overrides.
--   3. `overrides` - the actual highlight tweaks, written once against those
--                    semantic names and re-applied from a ColorScheme autocmd,
--                    so they survive live theme switches.
--
-- To change the active theme, edit `prefs.default` (or just :colorscheme at
-- runtime - lazy.nvim loads the plugin on demand via ColorSchemePre).

local prefs = {
	default = "kanagawa", -- loaded at startup; everything else is on demand
	transparent = true,
	terminal_colors = true,
	italic_comments = true,
	dim_inactive = false,
	-- Indent guides, as "how much of the theme's `dim` colour to keep".
	-- The plain guides blend the rest toward the background (lower = fainter),
	-- the active scope blends the rest toward the foreground (lower = brighter).
	indent_guide_blend = 0.5,
	indent_scope_blend = 0.65,
}

--------------------------------------------------------------------------------
-- Palette adapters
--------------------------------------------------------------------------------

local function hl(name)
	local ok, group = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
	return ok and group or {}
end

---@param n integer? 24-bit color as returned by nvim_get_hl
local function hex(n)
	return n and string.format("#%06x", n) or nil
end

-- Mix `fg` toward `bg`. alpha 1 keeps `fg`, alpha 0 returns `bg`.
---@param fg string? "#rrggbb"
---@param bg string? "#rrggbb"
---@param alpha number
local function blend(fg, bg, alpha)
	if not fg or not bg then
		return fg
	end
	local function parse(c)
		c = c:gsub("^#", "")
		return tonumber(c:sub(1, 2), 16), tonumber(c:sub(3, 4), 16), tonumber(c:sub(5, 6), 16)
	end
	local r1, g1, b1 = parse(fg)
	local r2, g2, b2 = parse(bg)
	if not (r1 and b1 and r2 and b2) then
		return fg
	end
	local function mix(a, b)
		return math.floor(a * alpha + b * (1 - alpha) + 0.5)
	end
	return string.format("#%02x%02x%02x", mix(r1, r2), mix(g1, g2), mix(b1, b2))
end

-- Fallback for themes without an adapter below: read what the theme already
-- defines. Good enough because every theme sets Normal/Comment/Diagnostic*.
local function palette_from_highlights()
	local normal = hl("Normal")
	return {
		bg = hex(normal.bg),
		panel = hex(hl("NormalFloat").bg or hl("Pmenu").bg or normal.bg),
		fg = hex(normal.fg),
		dim = hex(hl("Comment").fg or hl("NonText").fg),
		error = hex(hl("DiagnosticError").fg),
		warn = hex(hl("DiagnosticWarn").fg),
		info = hex(hl("DiagnosticInfo").fg),
		hint = hex(hl("DiagnosticHint").fg),
		ok = hex(hl("DiagnosticOk").fg),
	}
end

-- Keyed by the prefix of `vim.g.colors_name` (tokyonight-night, catppuccin-mocha, ...)
local palettes = {
	tokyonight = function()
		local c = require("tokyonight.colors").setup()
		return {
			bg = c.bg,
			panel = c.bg_dark,
			fg = c.fg,
			dim = c.fg_gutter,
			error = c.error,
			warn = c.warning,
			info = c.info,
			hint = c.hint,
			ok = c.green,
		}
	end,

	catppuccin = function()
		local c = require("catppuccin.palettes").get_palette()
		return {
			bg = c.base,
			panel = c.mantle,
			fg = c.text,
			dim = c.surface0,
			error = c.red,
			warn = c.yellow,
			info = c.sky,
			hint = c.teal,
			ok = c.green,
		}
	end,

	gruvbox = function()
		local c = require("gruvbox").palette
		if vim.o.background == "light" then
			return {
				bg = c.light0,
				panel = c.light0_hard,
				fg = c.dark1,
				dim = c.gray,
				error = c.faded_red,
				warn = c.faded_yellow,
				info = c.faded_blue,
				hint = c.faded_aqua,
				ok = c.faded_green,
			}
		end
		return {
			bg = c.dark0,
			panel = c.dark0_hard,
			fg = c.light1,
			dim = c.dark3,
			error = c.bright_red,
			warn = c.bright_yellow,
			info = c.bright_blue,
			hint = c.bright_aqua,
			ok = c.bright_green,
		}
	end,

	kanagawa = function()
		-- Only works once kanagawa has been loaded, which is always true here:
		-- this runs from a ColorScheme autocmd.
		local c = require("kanagawa.colors").setup()
		return {
			bg = c.theme.ui.bg,
			panel = c.theme.ui.bg_m3,
			fg = c.theme.ui.fg,
			dim = c.theme.ui.nontext,
			error = c.theme.diag.error,
			warn = c.theme.diag.warning,
			info = c.theme.diag.info,
			hint = c.theme.diag.hint,
			ok = c.theme.diag.ok,
		}
	end,
}

local function palette()
	local name = vim.g.colors_name or ""
	for prefix, adapter in pairs(palettes) do
		if name:find(prefix, 1, true) then
			local ok, p = pcall(adapter)
			if ok then
				-- Anything the adapter left nil is filled in from the theme's
				-- own highlight groups.
				return vim.tbl_extend("keep", p, palette_from_highlights())
			end
		end
	end
	return palette_from_highlights()
end

--------------------------------------------------------------------------------
-- Shared highlight overrides
--------------------------------------------------------------------------------

---@param p table semantic palette
local function overrides(p)
	local groups = {
		-- Squiggly (undercurl) diagnostics, like LazyVim/VSCode. `underline` in
		-- vim.diagnostic.config only turns the attribute on; the curl itself has
		-- to come from these groups.
		DiagnosticUnderlineError = { undercurl = true, sp = p.error },
		DiagnosticUnderlineWarn = { undercurl = true, sp = p.warn },
		DiagnosticUnderlineInfo = { undercurl = true, sp = p.info },
		DiagnosticUnderlineHint = { undercurl = true, sp = p.hint },
		DiagnosticUnderlineOk = { undercurl = true, sp = p.ok },

		MsgSeparator = { bg = "NONE" },

		-- Treesitter Context: let the buffer show through, keep only the
		-- separator, which is an underline coloured via `sp`.
		TreesitterContext = { bg = "NONE", fg = "NONE" },
		TreesitterContextBottom = { bg = "NONE", underline = true, sp = p.dim },
		TreesitterContextLineNumberBottom = { bg = "NONE", underline = true, sp = p.dim },

		-- Transparent window dividers. The glyphs are blanked out via fillchars
		-- in options.lua; clearing fg/bg here keeps the cell unpainted so the
		-- terminal background shows through.
		WinSeparator = { fg = p.dim, bg = "NONE" },

		-- Bufferline neo-tree offset header
		BufferlineOffsetDim = { fg = p.dim },
	}

	-- Transparent bufferline. Bufferline highlights every segment itself and
	-- those groups already come out bg-less under a transparent theme, but the
	-- tabline row is drawn on top of `TabLineFill`: any group that leaves `bg`
	-- unset inherits it from there. tokyonight/catppuccin clear TabLineFill as
	-- part of their transparent mode, kanagawa (and gruvbox) don't, which is why
	-- only those themes ended up with a solid bar. `TabLineSel` is deliberately
	-- left alone -- bufferline reads its bg to colour the selected indicator.
	if prefs.transparent then
		groups.TabLineFill = { bg = "NONE" }
		groups.TabLine = { bg = "NONE", fg = p.dim }
	end

	-- Indent guides (snacks.indent). Themes disagree badly here: tokyonight and
	-- catppuccin ship a snacks integration and set these themselves, while
	-- kanagawa and gruvbox don't, so snacks' own defaults kick in -- `NonText`
	-- for the guides and `Special` (a saturated accent) for the active scope.
	-- Both are anchored on the theme's dim colour: the plain guides fade toward
	-- the background, the active scope lifts toward the foreground, so the scope
	-- reads as brighter without becoming an accent colour.
	-- SnacksIndentChunk/SnacksIndentBlank link to these, so they follow along.
	if p.dim then
		groups.SnacksIndent = { fg = blend(p.dim, p.bg, prefs.indent_guide_blend) }
		groups.SnacksIndentScope = { fg = blend(p.dim, p.fg, prefs.indent_scope_blend) }
	end

	-- Panel tint: floats, popups and edge windows get an opaque, slightly
	-- darker background so they read as separate surfaces. A terminal can't do
	-- per-window alpha, so this is a real fill -- but with Ghostty at
	-- background-opacity 0.9 it just reads as "less transparent".
	if p.panel then
		for _, group in ipairs({
			"MasonNormal",
			"BlinkCmpMenu",
			"BlinkCmpDoc",
			"BlinkCmpSignatureHelp",
			"CursorLine",
		}) do
			groups[group] = { bg = p.panel }
		end
		-- Borders painted in the panel color, i.e. invisible seams.
		for _, group in ipairs({
			"MasonBorder",
			"BlinkCmpMenuBorder",
			"BlinkCmpDocBorder",
			"BlinkCmpSignatureHelpBorder",
		}) do
			groups[group] = { bg = p.panel, fg = p.panel }
		end
		-- Noice (LSP hover, command popup)
		groups.NoiceHover = { bg = p.panel, fg = p.fg }
		groups.NoicePopup = { bg = p.panel, fg = p.fg }
		-- Not used by any plugin: a semantic handle so other configs
		-- (plugins/lualine.lua) can read the panel tint without knowing
		-- anything about the active theme.
		groups.PanelNormal = { bg = p.panel, fg = p.fg }
		-- Edgy forces `Normal:EdgyNormal` on every edge window, so this one
		-- group tints neo-tree, Trouble, undotree, grug-far, Claude Code and the
		-- bottom terminal.
		groups.EdgyNormal = { bg = p.panel }
		groups.EdgyWinBar = { bg = p.panel, fg = p.fg, bold = true }
		groups.EdgyWinBarNC = { bg = p.panel, fg = p.dim }
	end

	if p.bg then
		groups.LazyNormal = { bg = p.bg }
		groups.SnacksPickerListVscode = { bg = p.bg }
	end

	-- The bottom two rows -- lualine's statusline and the message/command line
	-- under it -- are driven from one flag so they can never disagree. kanagawa
	-- is why this exists: it paints `MsgArea` with a solid tint even in
	-- transparent mode, leaving a dark slab beneath an otherwise see-through UI.
	-- plugins/lualine.lua reads the same flag for its own sections; `<leader>uo`
	-- toggles both.
	local bars = require("utils.transparency").bg(p.panel)
	if bars then
		for _, group in ipairs({ "MsgArea", "StatusLine", "StatusLineNC" }) do
			groups[group] = { bg = bars, fg = p.fg }
		end
	end

	return groups
end

-- Re-applied on every theme switch, not just at startup.
vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("colorscheme_overrides", { clear = true }),
	callback = function()
		for group, spec in pairs(overrides(palette())) do
			vim.api.nvim_set_hl(0, group, spec)
		end
	end,
})

--------------------------------------------------------------------------------
-- The themes themselves
--------------------------------------------------------------------------------

local themes = {
	{
		colorscheme = "tokyonight",
		main = "tokyonight",
		spec = {
			"folke/tokyonight.nvim",
			opts = {
				style = "night", -- `storm`, darker `night`, or light `day`
				transparent = prefs.transparent,
				terminal_colors = prefs.terminal_colors,
				styles = {
					comments = { italic = prefs.italic_comments },
					keywords = { italic = true },
					functions = {},
					variables = {},
					floats = "transparent",
				},
				dim_inactive = prefs.dim_inactive,
				lualine_bold = false,
				cache = true,
				plugins = { all = package.loaded.lazy == nil, auto = true },
			},
		},
	},

	{
		colorscheme = "catppuccin",
		main = "catppuccin",
		spec = {
			"catppuccin/nvim",
			name = "catppuccin",
			opts = {
				compile = true,
				flavour = "mocha",
				background = { light = "latte", dark = "mocha" },
				transparent_background = prefs.transparent,
				float = { transparent = prefs.transparent, solid = false },
				term_colors = prefs.terminal_colors,
				show_end_of_buffer = false,
				dim_inactive = { enabled = prefs.dim_inactive, shade = "dark", percentage = 0.5 },
				styles = {
					comments = prefs.italic_comments and { "italic" } or {},
					conditionals = prefs.italic_comments and { "italic" } or {},
				},
				default_integrations = true,
				auto_integrations = true,
				integrations = { nvim_web_devicons = true },
			},
			specs = {
				{
					"akinsho/bufferline.nvim",
					optional = true,
					opts = function(_, opts)
						if (vim.g.colors_name or ""):find("catppuccin") then
							opts.highlights = require("catppuccin.special.bufferline").get_theme()
						end
					end,
				},
			},
		},
	},

	{
		colorscheme = "kanagawa",
		main = "kanagawa",
		spec = {
			"rebelot/kanagawa.nvim",
			opts = {
				compile = true,
				theme = "wave", -- `wave`, darker `dragon`, or light `lotus`
				background = { dark = "wave", light = "lotus" },
				transparent = prefs.transparent,
				terminalColors = prefs.terminal_colors,
				dimInactive = prefs.dim_inactive,
				undercurl = true,
				commentStyle = { italic = prefs.italic_comments },
				keywordStyle = { italic = true },
				-- kanagawa's `transparent` only clears `Normal`; the gutter keeps
				-- painting `ui.bg_gutter` (sumiInk4), so LineNr/SignColumn/
				-- FoldColumn/DiagnosticSign*/GitSigns* stay a solid slab. Blanking
				-- the semantic color here fixes all of them at once.
				colors = {
					-- Kanagawa Plum: wave's backgrounds and lines retinted, text colours stock.
					palette = {
						sumiInk0 = "#141018",
						sumiInk1 = "#18141d",
						sumiInk2 = "#1c1721",
						sumiInk3 = "#1c1721",
						sumiInk4 = "#231d2a",
						sumiInk5 = "#38303f",
						sumiInk6 = "#4d4554",
						waveBlue1 = "#38303f",
						waveBlue2 = "#55407a",
					},
					theme = prefs.transparent and { all = { ui = { bg_gutter = "none" } } } or {},
				},
			},
		},
	},

	{
		colorscheme = "gruvbox",
		main = "gruvbox",
		spec = {
			"ellisonleao/gruvbox.nvim",
			opts = {
				transparent_mode = prefs.transparent,
				terminal_colors = prefs.terminal_colors,
				dim_inactive = prefs.dim_inactive,
				contrast = "", -- "hard", "soft" or ""
				undercurl = true,
				underline = true,
				bold = true,
				strikethrough = true,
				inverse = true, -- invert bg for search, diffs, statuslines, errors
				italic = {
					strings = true,
					emphasis = true,
					comments = prefs.italic_comments,
					operators = false,
					folds = true,
				},
			},
		},
	},
}

local specs = {}
for _, theme in ipairs(themes) do
	local spec = theme.spec
	spec.main = theme.main
	spec.priority = 1000
	-- Only the active theme loads at startup. The rest are pulled in by
	-- lazy.nvim's ColorSchemePre handler the moment you :colorscheme them, so
	-- they still show up in the colorscheme picker.
	spec.lazy = theme.colorscheme ~= prefs.default
	if not spec.lazy then
		spec.config = function(_, opts)
			require(theme.main).setup(opts)
			vim.cmd.colorscheme(theme.colorscheme)
		end
	end
	specs[#specs + 1] = spec
end

return specs
