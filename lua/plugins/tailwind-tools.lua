return {
	"luckasRanarison/tailwind-tools.nvim",
	dependencies = { "nvim-treesitter/nvim-treesitter" },
	ft = {
		"html",
		"css",
		"scss",
		"javascript",
		"javascriptreact",
		"typescript",
		"typescriptreact",
		"svelte",
		"vue",
	},
	opts = {
		-- Same principle as nvim-vtsls: DON'T let this plugin set up the
		-- tailwindcss server. It's already configured natively in lsp.lua via
		-- vim.lsp.config; override=true (the default) would re-register it
		-- through lspconfig and duplicate the client.
		server = { override = false },
		document_color = {
			enabled = true,
			kind = "inline", -- colored swatch inline next to bg-red-500 etc.
		},
		conceal = {
			enabled = false, -- opt-in via <leader>uC
			min_length = 20, -- only collapse genuinely long class lists
		},
		-- Built-in scale tables (text sizes, spacing, palette, borders). We drive
		-- this through +/- in dial.lua; the plugin's own global <C-a>/<C-x> maps
		-- are removed below so native increment stays put.
		keymaps = { smart_increment = { enabled = true } },
	},
	keys = {
		{ "<leader>uC", "<cmd>TailwindConcealToggle<cr>", desc = "Toggle Tailwind Conceal" },
	},
	config = function(_, opts)
		require("tailwind-tools").setup(opts)
		-- reclaim native <C-a>/<C-x>; increment is unified onto dial's +/-.
		pcall(vim.keymap.del, "n", "<c-a>")
		pcall(vim.keymap.del, "n", "<c-x>")
	end,
}
