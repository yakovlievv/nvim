-- Supermaven is OFF by default: the plugin is not loaded at all (no agent
-- binary spawned, no document listener) until <leader>at turns it on. Until
-- then <Tab> belongs to tabout.nvim; once loaded, the mapping below takes it
-- over and falls back to tabout when there is no suggestion.
local opts = {
	-- We map keys ourselves below so <Tab> can fall back to tabout.nvim.
	disable_keymaps = true,
	ignore_filetypes = {
		markdown = true,
		text = true,
		gitcommit = true,
		gitrebase = true,
		help = true,
	},
	color = {
		suggestion_color = "#6c7086",
		cterm = 244,
	},
	log_level = "info",
	disable_inline_completion = false,
}

-- setup() starts the agent, so it is deferred to the first <leader>at press
-- instead of running from config().
local setup_done = false

return {
	"supermaven-inc/supermaven-nvim",
	keys = {
		{
			"<leader>at",
			function()
				local api = require("supermaven-nvim.api")
				if setup_done then
					api.toggle()
				else
					require("supermaven-nvim").setup(opts)
					setup_done = true
				end
				if api.is_running() then
					vim.notify("Supermaven enabled", vim.log.levels.INFO, { title = "Supermaven" })
				else
					vim.notify("Supermaven disabled", vim.log.levels.WARN, { title = "Supermaven" })
				end
			end,
			desc = "Toggle Supermaven",
		},
	},
	config = function()
		local preview = require("supermaven-nvim.completion_preview")

		-- <Tab>: accept the AI suggestion if one is showing, otherwise tabout/insert a tab.
		vim.keymap.set("i", "<Tab>", function()
			if preview.has_suggestion() then
				preview.on_accept_suggestion()
			else
				require("tabout").tabout()
			end
		end, { silent = true, desc = "Supermaven accept / tabout" })

		vim.keymap.set("i", "<C-]>", preview.on_dispose_inlay, { silent = true, desc = "Supermaven clear suggestion" })
	end,
}
