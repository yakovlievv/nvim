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
}
