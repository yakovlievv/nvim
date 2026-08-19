return {
	"folke/trouble.nvim",
	cmd = "Trouble",
	opts = {
		focus = true,
	},
	keys = {
		{ "<leader>tx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
		{ "<leader>tX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics (Trouble)" },
		{ "<leader>ts", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols (Trouble)" },
		{
			"<leader>tS",
			"<cmd>Trouble lsp toggle focus=false win.position=right<cr>",
			desc = "LSP refs/defs/impls (Trouble)",
		},
		{ "<leader>tl", "<cmd>Trouble loclist toggle<cr>", desc = "Location List (Trouble)" },
		{ "<leader>tt", "<cmd>Trouble todo toggle<cr>", desc = "Location List (Trouble)" },
		{ "<leader>tq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix List (Trouble)" },
		{ "<leader>tr", "<cmd>Trouble lsp_references toggle<cr>", desc = "Quickfix List (Trouble)" },
		{
			"]t",
			function()
				require("trouble").next({ skip_groups = true, jump = true })
			end,
			desc = "Next Trouble item",
		},
		{
			"[t",
			function()
				require("trouble").prev({ skip_groups = true, jump = true })
			end,
			desc = "Prev Trouble item",
		},
	},
}
