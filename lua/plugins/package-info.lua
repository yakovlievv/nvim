return {
	"vuki656/package-info.nvim",
	dependencies = { "MunifTanjim/nui.nvim" },
	-- package-info drives itself through BufEnter autocmds registered at setup(),
	-- so it must load before you navigate to a package.json. VeryLazy registers
	-- them at startup; ft="json" would load too late and miss the first buffer.
	event = "VeryLazy",
	opts = {
		autostart = true, -- annotate versions automatically on opening package.json
		hide_up_to_date = true, -- show every dep (set true to only flag outdated)
		-- Package manager is auto-detected on each package.json entry
		-- (npm/yarn/pnpm/bun), checking the file's dir AND the git root for
		-- monorepos/workspaces. Nothing to set for pnpm — it just works.
	},
	config = function(_, opts)
		local pi = require("package-info")
		pi.setup(opts)

		-- Keymaps live only in package.json buffers (these actions are
		-- meaningless elsewhere, and <leader>n is already taken globally).
		local function set_keys(buf)
			local function map(lhs, fn, desc)
				vim.keymap.set("n", lhs, fn, { buffer = buf, silent = true, desc = desc })
			end
			map("<leader>ps", pi.toggle, "Package: show/hide versions")
			map("<leader>pu", pi.update, "Package: update (line)")
			map("<leader>pd", pi.delete, "Package: delete (line)")
			map("<leader>pi", pi.install, "Package: install new")
			map("<leader>pc", pi.change_version, "Package: change version (line)")
		end

		vim.api.nvim_create_autocmd("BufReadPost", {
			pattern = "package.json",
			group = vim.api.nvim_create_augroup("package_info_keys", { clear = true }),
			callback = function(ev)
				set_keys(ev.buf)
			end,
		})

		-- If nvim was launched directly on a package.json, its BufReadPost/BufEnter
		-- already fired before this loaded — wire keys and replay BufEnter so
		-- package-info detects the manager and autostarts for that buffer.
		if vim.fn.expand("%:t") == "package.json" then
			set_keys(0)
			vim.api.nvim_exec_autocmds("BufEnter", { buffer = 0 })
		end
	end,
}
