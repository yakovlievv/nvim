-- Bootstraps luarocks and installs rocks for neovim's lua runtime.
-- Currently only needed for nvim-spider's UTF-8 (Unicode word motion) support.
return {
	"vhyrro/luarocks.nvim",
	priority = 1000, -- must load before any plugin that requires a rock
	lazy = false,
	config = function()
		local paths = require("luarocks-nvim.paths")

		-- luarocks vendors dkjson under luarocks/vendor/, but its package loader
		-- does `require("dkjson")` (plain), so it fails and prints a scary error.
		-- Preloading the vendored copy silences the loader error.
		local vendor = paths.plugin .. "/.rocks/share/lua/5.1/luarocks/vendor/dkjson.lua"
		if vim.uv.fs_stat(vendor) then
			package.preload["dkjson"] = function()
				return loadfile(vendor)()
			end
		end

		-- Fast path: the rock is already compiled, so just put its lib dir on
		-- package.cpath (cheap) and let `require("lua-utf8")` resolve directly.
		-- We deliberately DON'T call luarocks-nvim's setup() here: its
		-- rocks.ensure() shells out to `luarocks list` synchronously on every
		-- startup (~120ms), AND require("luarocks.loader") pulls in the whole
		-- luarocks.core.* chain + on-disk rocks-tree detection (~19ms) just to
		-- enable multi-version rock resolution we don't use. See CONFIG.md.
		if vim.uv.fs_stat(paths.rtp_lib .. "/lua-utf8.so") then
			package.path = package.path .. ";" .. table.concat(paths.share, ";")
			package.cpath = package.cpath .. ";" .. paths.lib
			vim.opt.rtp:append(paths.rtp_lib)
		else
			-- Rock missing (e.g. fresh machine): fall back to the full setup,
			-- which installs it after the build stage completes.
			require("luarocks-nvim").setup({ rocks = { "luautf8" } })
		end
	end,
}
