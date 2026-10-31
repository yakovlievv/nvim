return {
	"folke/snacks.nvim",
	lazy = false,
	priority = 1000,
	opts = {
		dashboard = require("plugins.snacks.dashboard"),
		picker = require("plugins.snacks.picker"),
		terminal = require("plugins.snacks.terminal"),
		animate = { enabled = true },
		bigfile = { enabled = true },
		indent = { enabled = true },
		input = { enabled = true },
		bufdelete = { enabled = true },
		quickfile = { enabled = true },
		statuscolumn = { enabled = true },
		words = { enabled = true },
		image = { enabled = vim.env.SSH_CONNECTION == nil },
		scratch = { enabled = true },

		notifier = { enabled = false },
		scope = { enabled = false },
		scroll = { enabled = false, animate = { duration = { step = 4, total = 150 }, easing = "linear" } },
		explorer = { enabled = false },
	},

	keys = require("plugins.snacks.keys"),

	config = function(_, opts)
		-- Upstream skips the XTVERSION query under tmux only when extended-keys is "on".
		-- With "always" the reply (e.g. "ghostty 1.3.1") plus a bracketed paste leak into the buffer.
		-- Remove once https://github.com/folke/snacks.nvim/pull/2864 is merged.
		local term = require("snacks.image.terminal")
		local detect = term._detect
		term._detect = function(cb)
			local system = vim.fn.system
			vim.fn.system = function(cmd, ...)
				local out = system(cmd, ...)
				if type(cmd) == "table" and cmd[1] == "tmux" and cmd[2] == "show" then
					out = out:gsub(" always(%s*)$", " on%1")
				end
				return out
			end
			local ok, err = pcall(detect, cb)
			vim.fn.system = system
			if not ok then
				error(err, 0)
			end
		end

		require("snacks").setup(opts)
	end,
}
