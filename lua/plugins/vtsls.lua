return {
	-- Thin command wrapper over the vtsls language server. We DON'T use its
	-- lspconfig path (vtsls is configured natively in lsp.lua via
	-- vim.lsp.config); we only use its `commands` table + `_on_attach` hook,
	-- which are wired up in the LspAttach autocmd. Loads on demand the first
	-- time something requires("vtsls").
	"yioneko/nvim-vtsls",
	lazy = true,
}
