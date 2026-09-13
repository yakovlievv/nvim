return {
	"rachartier/tiny-inline-diagnostic.nvim",
	event = "VeryLazy",
	priority = 1000,
	config = function()
		require("tiny-inline-diagnostic").setup({
			-- Available: "modern", "classic", "minimal", "powerline", "ghost", "simple", "nonerdfont", "amongus"
			preset = "simple",
			options = {
				multilines = {
					enabled = true,
					show_multiple_glyphs = false,
				},
				use_icons_from_diagnostic = true,
				show_source = {
					enabled = false,
					if_many = true, -- Only show source if multiple sources exist for the same diagnostic
				},
				-- this is a cool options that only shows the diagnostic count instead of a full message
				-- add_messages = {
				-- 	display_count = true,
				-- },
			},
		})
		vim.diagnostic.config({ virtual_text = false }) -- Disable Neovim's default virtual text diagnostics
	end,
}
