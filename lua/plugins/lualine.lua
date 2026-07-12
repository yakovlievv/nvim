return {
	"nvim-lualine/lualine.nvim",
	event = "VeryLazy",
	dependencies = { "nvim-mini/mini.icons", "catppuccin" },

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
				theme = "auto",
				globalstatus = vim.o.laststatus == 3,
				component_separators = { left = "", right = "" },
				section_separators = { left = "", right = "" },
				disabled_filetypes = { statusline = { "dashboard", "snacks_dashboard" } },
			},

			sections = {
				lualine_a = { "mode" },
				lualine_b = {
					"branch",
					-- Git diff
				},

				lualine_c = {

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
					{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
					{ utils.pretty_path },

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
							return "  " .. require("dap").status()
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
							return { fg = "#fab387" }
						end,
					},
				},

				lualine_y = {
					"diagnostics",
					{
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
					-- {
					-- 	"lsp_status",
					-- 	icon = "",
					-- 	symbols = {
					-- 		spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" },
					-- 		done = "✓",
					-- 		separator = "  ",
					-- 	},
					-- 	ignore_lsp = {},
					-- 	show_name = true,
					-- },
				},
			},
			extensions = { "lazy", "mason", "quickfix" },
		})
	end,
}
