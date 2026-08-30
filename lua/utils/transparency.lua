-- Transparency of the two bars at the bottom of the screen: lualine's
-- statusline, and the message/command line directly under it.
--
-- They share one flag on purpose. They sit on adjacent rows, so painting only
-- one of them looks worse than either state on its own -- a slab with a hole in
-- it. That is also why the flag has to cover MsgArea: themes disagree about it
-- (kanagawa paints it with a solid tint even under `transparent = true`, while
-- tokyonight and gruvbox leave it unset), so without this the cmdline would be a
-- dark bar under the statusline on some themes and bare terminal on others.
--
-- Two consumers read this:
--   * plugins/lualine.lua   -- when it builds its (flattened) theme
--   * plugins/colorscheme.lua -- when it paints MsgArea/StatusLine
--
-- Both already re-read it from a `ColorScheme` autocmd, so `set()` just fires
-- that event rather than reaching into either of them: colorscheme.lua repaints
-- the highlight groups, then lualine re-runs `setup()` (it installs its own
-- ColorScheme handler), which re-invokes the theme function. Registration order
-- puts colorscheme.lua first, so lualine reads an already-updated PanelNormal.

local M = {}

-- Opaque by default: both rows sit on the shared panel tint, so the bottom of
-- the screen reads as one continuous surface with the edgy sidebars. Flip it
-- with `<leader>uo` to let the terminal show through instead.
M.enabled = false

--- Background for the bottom bars: "NONE" while transparent, else `opaque`.
---@param opaque string? colour to fall back to when transparency is off
---@return string?
function M.bg(opaque)
	return M.enabled and "NONE" or opaque
end

--- Set the flag and re-apply everything that depends on it.
---@param enabled boolean
function M.set(enabled)
	M.enabled = enabled
	vim.api.nvim_exec_autocmds("ColorScheme", { modeline = false })
end

return M
