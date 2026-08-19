local M = {}

-- Borrow the *foreground* of a normal highlight group (Comment, Bold, ...) for
-- a piece of text inside a lualine component.
--
-- The naive version of this is `"%#Comment#" .. text .. "%*"`, but that paints
-- the text with Comment's own background -- which is unset, so it falls back to
-- `StatusLine` -- while the rest of the section keeps the lualine section
-- background. `%*` then resets to `StatusLine` too, so everything after it
-- changes colour as well. Whether that is visible depends entirely on the
-- colorscheme: tokyonight uses `bg_statusline` for both `StatusLine` and
-- lualine's section c, so the seam is invisible; kanagawa uses `bg_m3` for
-- `StatusLine` and `bg_p1` for section c, so the path renders as a dark patch.
--
-- Instead, register a lualine-owned highlight (which inherits the section
-- background) carrying only the fg/bold/italic we want, and close with the
-- component's own default highlight rather than `%*`.
---@param component table lualine component, passed to function components as `self`
---@param text string
---@param hl_group string?
function M.format_hl(component, text, hl_group)
	if not hl_group or hl_group == "" then
		return text
	end

	component.hl_cache = component.hl_cache or {}
	local token = component.hl_cache[hl_group]

	if not token then
		local utils = require("lualine.utils.utils")
		local gui = {}
		for _, attr in ipairs({ "bold", "italic" }) do
			if utils.extract_highlight_colors(hl_group, attr) then
				gui[#gui + 1] = attr
			end
		end
		token = component:create_hl({
			fg = utils.extract_highlight_colors(hl_group, "fg"),
			gui = #gui > 0 and table.concat(gui, ",") or nil,
		}, "pretty_path_" .. hl_group)
		component.hl_cache[hl_group] = token
	end

	return component:format_hl(token) .. text .. component:get_default_hl()
end

-- Pretty path component
---@param component table lualine passes the component itself as the first arg
function M.pretty_path(component)
	local path = vim.fn.expand("%:p")
	if path == "" then
		return ""
	end

	-- Get relative path from cwd
	local cwd = vim.fn.getcwd()
	if path:find(cwd, 1, true) == 1 then
		path = path:sub(#cwd + 2)
	end

	-- Split path into parts
	local sep = package.config:sub(1, 1)
	local parts = vim.split(path, "[\\/]")

	-- Shorten if too long (keep first, last 2, and ellipsis)
	if #parts > 3 then
		parts = { parts[1], "…", parts[#parts - 1], parts[#parts] }
	end

	-- Build the path with separate highlights
	if #parts == 1 then
		-- Only filename, no directory
		local hl = vim.bo.modified and "Constant" or "Bold"
		return M.format_hl(component, parts[1], hl)
	else
		-- Separate directory and filename
		local filename = table.remove(parts)
		local dirpath = table.concat(parts, sep) .. sep

		-- Apply different highlights
		local dir_hl = "Comment" -- Dimmed for directory
		local file_hl = vim.bo.modified and "Constant" or "Bold"

		return M.format_hl(component, dirpath, dir_hl) .. M.format_hl(component, filename, file_hl)
	end
end

return M
