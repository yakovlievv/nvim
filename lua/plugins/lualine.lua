return {
	"nvim-lualine/lualine.nvim",
	event = "VeryLazy",
	dependencies = { "nvim-mini/mini.icons" },

	init = function()
		vim.g.lualine_laststatus = vim.o.laststatus
		if vim.fn.argc(-1) > 0 then
			vim.o.statusline = " "
		else
			vim.o.laststatus = 0
		end
	end,

	config = function()
		local snacks = require("snacks")
		local utils = require("utils.lualine")
		local icons = require("utils.icons")

		---@param group string
		---@param attr "fg"|"bg"
		---@return string? "#rrggbb"
		local function hl_color(group, attr)
			local ok, spec = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
			local c = ok and spec[attr] or nil
			return c and string.format("#%06x", c) or nil
		end

		-- Mode accent colours, keyed by lualine's mode names ("normal", "insert",
		-- ...). Replaced wholesale by `theme()` below, read back by the mode dot;
		-- the dot's colour function closes over the variable, so rebinding it on a
		-- theme switch is picked up on the next draw.
		local mode_accents = {}

		-- lualine's `auto` theme derives the *normal* accent from a background
		-- colour (PmenuSel/TabLineSel bg). That is a surface tint, not an accent:
		-- fine behind a block of text, nearly invisible as a lone dot -- on
		-- catppuccin it comes out #35374a, all but gone against the panel. Every
		-- other mode is already taken from a syntax *foreground*, so only this one
		-- needs help.
		--
		-- Candidates are tried in order and one is rejected if it matches another
		-- mode's accent, because the dot's whole job is telling the modes apart.
		-- Themes that ship their own lualine theme already pick `Function` here
		-- (kanagawa, tokyonight), so this agrees with them; catppuccin gains a real
		-- blue. On gruvbox every candidate collides -- it paints Function,
		-- Directory and String the same green, and Identifier/Special are already
		-- spoken for -- so it keeps the grey the theme chose, which is at least
		-- distinct from the other modes by construction.
		---@param accents table<string, string> mode accents, `normal` not yet set
		---@return string? "#rrggbb"
		local function normal_accent(accents)
			local taken = {}
			for mode, color in pairs(accents) do
				if mode ~= "normal" then
					taken[color:lower()] = true
				end
			end
			for _, group in ipairs({ "Function", "Directory", "Identifier", "Special" }) do
				local c = hl_color(group, "fg")
				if c and not taken[c:lower()] then
					return c
				end
			end
		end

		-- Flatten the statusline into a single surface.
		--
		-- lualine's resolved theme paints section `a` with a saturated mode accent
		-- and `b` with a second tint, which is the blocky/powerline look. Instead
		-- every section gets one background -- either nothing at all, or the shared
		-- panel colour (`PanelNormal`, set per-theme in plugins/colorscheme.lua),
		-- depending on utils/transparency.lua -- so the bar is a single flat
		-- surface, and the mode accent survives only as the colour of one dot in
		-- section `a`.
		--
		-- Foregrounds are assigned per section letter. lualine maps x->c, y->b and
		-- z->a (highlight.lua's `section_highlight_map`), so setting a/b/c is
		-- enough; components that carry their own colours (diff, diagnostics,
		-- noice, pretty_path) override these anyway.
		--
		-- The deepcopy is load-bearing. `load_theme` runs the theme file through
		-- `dofile`, but a theme file is free to `require` another one -- lualine's
		-- own `themes/gruvbox.lua` is just `return require('lualine.themes.
		-- gruvbox_dark')`, and that inner module *is* cached. Flattening it in
		-- place would overwrite the cached accents with the panel colour, so the
		-- next resolve would capture panel-on-panel and the dot would vanish.
		-- Mutate a private copy and the theme modules stay pristine.
		--
		-- lualine re-invokes a function `theme` on every `setup_theme()`,
		-- including from its own ColorScheme autocmd, so this runs again on every
		-- live theme switch -- which is exactly why it has to be re-entrant.
		local function theme()
			local resolved = vim.deepcopy(require("lualine.utils.loader").load_theme("auto"))

			-- Built fresh and rebound rather than written into the existing table:
			-- themes disagree about which modes they define, and merging would let
			-- a key the new theme omits keep the *previous* theme's colour.
			local accents = {}
			for mode, sections in pairs(resolved) do
				if sections.a and sections.a.bg then
					accents[mode] = sections.a.bg
				end
			end

			accents.normal = normal_accent(accents) or accents.normal
			-- Most themes define no `terminal` block; lualine's own auto theme
			-- aliases it to `command`, so do the same rather than letting terminal
			-- mode fall through to the normal accent and look like normal mode.
			accents.terminal = accents.terminal or accents.command
			mode_accents = accents

			-- modicator reads these groups to colour CursorLineNr; its lualine
			-- integration can't see a function theme or the mode_dot component, so
			-- set them here from the same accents (re-runs on every theme switch).
			local mode_groups = {
				NormalMode = accents.normal,
				InsertMode = accents.insert,
				VisualMode = accents.visual,
				SelectMode = accents.visual,
				CommandMode = accents.command,
				ReplaceMode = accents.replace,
				TerminalMode = accents.terminal,
				TerminalNormalMode = accents.normal,
			}
			for group, fg in pairs(mode_groups) do
				if fg then
					vim.api.nvim_set_hl(0, group, { fg = fg })
				end
			end

			-- "NONE" while transparency is on, so the terminal shows through the
			-- whole row; the shared panel tint otherwise. utils/transparency.lua
			-- paints the cmdline underneath from the same flag.
			local panel = require("utils.transparency").bg(hl_color("PanelNormal", "bg"))
			local fg = hl_color("PanelNormal", "fg") or hl_color("Normal", "fg")
			local dim = hl_color("Comment", "fg")
			local fgs = { a = dim, b = fg, c = dim, x = dim, y = fg, z = dim }

			for _, sections in pairs(resolved) do
				for letter, spec in pairs(sections) do
					spec.bg = panel or spec.bg
					spec.fg = fgs[letter] or spec.fg
					spec.gui = nil -- no bold slab in section a
				end
			end

			return resolved
		end

		-- Mode, as a dot. The colour is a function so it is re-evaluated on every
		-- draw; returning only `fg` lets lualine fill the background from the
		-- section default, i.e. the flat panel colour.
		local mode_dot = {
			function()
				return "●"
			end,
			padding = { left = 1, right = 1 },
			color = function()
				local key = require("lualine.highlight").get_mode_suffix():sub(2)
				local accent = mode_accents[key] or mode_accents.normal
				return accent and { fg = accent } or {}
			end,
		}

		-- Breadcrumbs via trouble.nvim symbols (same approach as LazyVim)
		local symbols = require("trouble").statusline({
			mode = "lsp_document_symbols",
			groups = {},
			title = false,
			filter = { range = true },
			format = "{kind_icon}{symbol.name:Icon}",
			hl_group = "lualine_c_normal",
		})
		vim.opt.laststatus = 3

		require("lualine").setup({
			options = {
				theme = theme,
				globalstatus = vim.o.laststatus == 3,
				component_separators = { left = "", right = "" },
				section_separators = { left = "", right = "" },
				disabled_filetypes = { statusline = { "dashboard", "snacks_dashboard" } },
			},

			sections = {
				lualine_a = { mode_dot },

				lualine_b = {
					"branch",
					{
						"diff",
						symbols = {
							added = icons.git_diff.added,
							modified = icons.git_diff.modified,
							removed = icons.git_diff.removed,
						},
						source = function()
							local gitsigns = vim.b.gitsigns_status_dict
							if gitsigns then
								return {
									added = gitsigns.added,
									modified = gitsigns.changed,
									removed = gitsigns.removed,
								}
							end
						end,
					},
				},

				lualine_c = {
					{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
					-- left = 0: the filetype component already emits a trailing space
					-- after the icon, so the default left padding would double it.
					{ utils.pretty_path, padding = { left = 0, right = 1 } },

					-- Breadcrumbs (LSP document symbols via trouble.nvim)
					-- {
					-- 	symbols.get,
					-- 	cond = function()
					-- 		return vim.b.trouble_lualine ~= false and symbols.has()
					-- 	end,
					-- },
				},

				lualine_x = {
					snacks.profiler.status(),

					-- DAP status
					{
						function()
							return "  " .. require("dap").status()
						end,
						cond = function()
							return package.loaded["dap"] and require("dap").status() ~= ""
						end,
						color = function()
							return { fg = snacks.util.color("Debug") }
						end,
					},

					-- Noice command status (first, like LazyVim)
					{
						function()
							return require("noice").api.status.command.get()
						end,
						cond = function()
							return package.loaded["noice"] and require("noice").api.status.command.has()
						end,
						color = function()
							return { fg = snacks.util.color("Statement") }
						end,
					},

					-- Noice mode (macro recording, etc)
					{
						function()
							return require("noice").api.status.mode.get()
						end,
						cond = function()
							return package.loaded["noice"] and require("noice").api.status.mode.has()
						end,
						color = function()
							return { fg = snacks.util.color("Constant") }
						end,
					},

					-- Lazy updates
					{
						require("lazy.status").updates,
						cond = require("lazy.status").has_updates,
						color = function()
							return { fg = snacks.util.color("Special") }
						end,
					},
				},

				lualine_y = {
					{
						"diagnostics",
						symbols = {
							error = icons.diagnostics.error,
							warn = icons.diagnostics.warn,
							info = icons.diagnostics.info,
							hint = icons.diagnostics.hint,
						},
					},
					{
						function()
							local venv = vim.env.VIRTUAL_ENV
							if not venv or venv == "" then
								return ""
							end
							return " " .. vim.fn.fnamemodify(venv, ":t")
						end,
						cond = function()
							return vim.env.VIRTUAL_ENV ~= nil and vim.env.VIRTUAL_ENV ~= ""
						end,
						color = function()
							return { fg = snacks.util.color("Special") }
						end,
					},
				},

				lualine_z = {
					{ "progress", separator = " ", padding = { left = 1, right = 0 } },
					{ "location", padding = { left = 0, right = 1 } },
				},
			},
			extensions = { "lazy", "mason", "quickfix" },
		})
	end,
}
