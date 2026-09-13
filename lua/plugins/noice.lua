return {
	"folke/noice.nvim",
	event = "VeryLazy",
	dependencies = {
		"MunifTanjim/nui.nvim",
	},
	init = function()
		vim.opt.cmdheight = 0
	end,
	config = function()
		require("noice").setup({
			cmdline = {
				enabled = true,
				view = "cmdline", -- view for rendering the cmdline. Change to `cmdline` to get a classic cmdline at the bottom
				format = {

					-- conceal: (default=true) This will hide the text in the cmdline that matches the pattern.
					-- view: (default is cmdline view)
					-- icon_hl_group: optional hl_group for the icon
					-- opts: any options passed to the view
					-- title: set to anything or empty string to hide
					-- cmdline = { pattern = "^:", icon = "", lang = "vim" },
					cmdline = { pattern = "^:", icon = ">", lang = "vim" },
					search_down = { kind = "search", pattern = "^/", icon = " ", lang = "regex" },
					search_up = { kind = "search", pattern = "^%?", icon = " ", lang = "regex" },
					filter = { pattern = "^:%s*!", icon = "$", lang = "bash" },
					lua = { pattern = { "^:%s*lua%s+", "^:%s*lua%s*=%s*", "^:%s*=%s*" }, icon = "", lang = "lua" },
					help = { pattern = "^:%s*he?l?p?%s+", icon = "" },
					input = { view = "cmdline", icon = "󰥻 " }, -- Used by input()
					-- lua = false, -- to disable a format, set to `false`
				},
			},
			routes = {
				{ filter = { event = "msg_show", kind = "confirm" }, view = "cmdline" },
			},
			messages = {
				enabled = true,
				view = "mini", -- default view for messages
				view_error = "mini", -- view for errors
				view_warn = "mini", -- view for warnings
				view_history = "messages", -- view for :messages
			},
			lsp = {
				signature = { enabled = false },
				override = {
					["vim.lsp.util.convert_input_to_markdown_lines"] = true,
					["vim.lsp.util.stylize_markdown"] = true,
				},
			},
			presets = {
				bottom_search = true,
				command_palette = false,
				long_message_to_split = true,
				inc_rename = true,
				lsp_doc_border = false, -- add a border to hover docs and signature help
			},

			-- routes = {
			-- 	{
			-- 		view = "notify",
			-- 		filter = { event = "msg_show", kind = { "echo", "echomsg" } },
			-- 	},
			-- 	{
			-- 		filter = { event = "notify", find = "No information available" },
			-- 		opts = { skip = true },
			-- 	},
			-- 	{
			-- 		filter = {
			-- 			event = "lsp",
			-- 			kind = "progress",
			-- 			cond = function(message)
			-- 				local client = vim.tbl_get(message.opts, "progress", "client")
			-- 				return client == "basedpyright" or client == "ruff"
			-- 			end,
			-- 		},
			-- 		opts = { skip = true },
			-- 	},
			-- },
		})

		-- confirm() on nvim>=0.11 arrives as msg_show(confirm) + cmdline_show(prompt).
		-- noice glues them once, then (a) never resets its msg_show dedup so an
		-- identical second prompt is dropped, and (b) forgets the question on any
		-- redraw (stray key) leaving only the buttons. Keep the merged message for
		local Msg, State = require("noice.ui.msg"), require("noice.ui.state")
		-- the whole prompt and add a fake cursor.
		local Cmdline, Manager = require("noice.ui.cmdline"), require("noice.message.manager")
		local on_confirm, on_show = Msg.on_confirm, Cmdline.on_show
		local pending ---@type { msg: NoiceMessage, prompt: string, hidden: boolean }?
		Msg.on_confirm = function(event, kind, content)
			State.clear(event)
			return on_confirm(event, kind, content)
		end
		Cmdline.on_show = function(event, content, pos, firstc, prompt, ...)
			if Cmdline.confirm_message then
				local m = Cmdline.confirm_message
				Cmdline.confirm_message = nil
				m:append(prompt)
				m:append(" ", "NoiceCursor")
				pending = { msg = m, prompt = prompt }
			end
			if pending and pending.prompt == prompt then
				pending.hidden = false
				Manager.add(pending.msg)
				Cmdline._on_hide = function()
					local p = pending
					p.hidden = true
					-- an invalid key re-prompts (hide+show in one batch); only drop if still hidden
					vim.schedule(function()
						if p.hidden then
							Manager.remove(p.msg)
							if pending == p then
								pending = nil
							end
						end
					end)
				end
				return
			end
			pending = nil
			return on_show(event, content, pos, firstc, prompt, ...)
		end
	end,
}
