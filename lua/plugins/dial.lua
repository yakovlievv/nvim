local function dial(increment, g)
	local mode = vim.fn.mode(true)
	local is_visual = mode == "v" or mode == "V" or mode == "\22"
	local func = (increment and "inc" or "dec") .. (g and "_g" or "_") .. (is_visual and "visual" or "normal")
	local group = vim.g.dials_by_ft[vim.bo.filetype] or "default"
	return require("dial.map")[func](group)
end

-- True when the cursor sits inside a Tailwind class attribute. Uses
-- tailwind-tools' own treesitter class ranges, and only after that plugin has
-- loaded (ft-gated to web files) — so pressing +/- in a lua/python buffer
-- never pulls tailwind-tools in.
local function in_tw_class()
	if not package.loaded["tailwind-tools"] then
		return false
	end
	local ok, classes = pcall(require, "tailwind-tools.classes")
	if not ok then
		return false
	end
	local pos = vim.api.nvim_win_get_cursor(0)
	local row, col = pos[1] - 1, pos[2]
	local ok_ranges, ranges = pcall(classes.get_ranges, 0)
	if not ok_ranges or type(ranges) ~= "table" then
		return false
	end
	for _, r in pairs(ranges) do
		local sr, sc, er, ec = r[1], r[2], r[3], r[4]
		if row >= sr and row <= er and (row > sr or col >= sc) and (row < er or col <= ec) then
			return true
		end
	end
	return false
end

-- Normal-mode +/- : inside a Tailwind class, use tailwind-tools' scale-aware
-- step (text-md->text-lg, p-11->p-12->p-14, bg-gray-100->200, border-2->4);
-- everywhere else fall back to dial with the filetype's augend group.
-- manipulate() keeps v:count and dot-repeat (it drives the g@ operator).
local function inc_dec(increment)
	if in_tw_class() then
		pcall(vim.cmd, increment and "TailwindIncrement" or "TailwindDecrement")
		return
	end
	local group = vim.g.dials_by_ft[vim.bo.filetype] or "default"
	require("dial.map").manipulate(increment and "increment" or "decrement", "normal", group)
end

return {
	"monaqa/dial.nvim",
	keys = {
		-- normal mode: tailwind-aware (non-expr; dot-repeat preserved via g@)
		{ "+", function() inc_dec(true) end, desc = "Increment (tailwind-aware)", mode = "n" },
		{ "-", function() inc_dec(false) end, desc = "Decrement (tailwind-aware)", mode = "n" },
		-- visual + g-variants: pure dial (smart increment is normal-only)
		{ "+", function() return dial(true) end, expr = true, desc = "Increment", mode = "v" },
		{ "-", function() return dial(false) end, expr = true, desc = "Decrement", mode = "v" },
		{ "g+", function() return dial(true, true) end, expr = true, desc = "Increment (g)", mode = { "n", "x" } },
		{ "g-", function() return dial(false, true) end, expr = true, desc = "Decrement (g)", mode = { "n", "x" } },
	},
	opts = function()
		local augend = require("dial.augend")

		local logical_alias = augend.constant.new({
			elements = { "&&", "||" },
			word = false,
			cyclic = true,
		})

		local ordinal_numbers = augend.constant.new({
			elements = { "first", "second", "third", "fourth", "fifth", "sixth", "seventh", "eighth", "ninth", "tenth" },
			word = false,
			cyclic = true,
		})

		local months = augend.constant.new({
			elements = {
				"January",
				"February",
				"March",
				"April",
				"May",
				"June",
				"July",
				"August",
				"September",
				"October",
				"November",
				"December",
			},
			word = true,
			cyclic = true,
		})

		return {
			dials_by_ft = {
				css = "css",
				javascript = "typescript",
				typescript = "typescript",
				typescriptreact = "typescript",
				javascriptreact = "typescript",
				json = "json",
				lua = "lua",
				markdown = "markdown",
				sass = "css",
				scss = "css",
				python = "python",
			},
			groups = {
				default = {
					augend.integer.alias.decimal,
					augend.integer.alias.decimal_int,
					augend.integer.alias.hex,
					augend.date.alias["%Y/%m/%d"],
					augend.date.alias["%Y-%m-%d"],
					augend.constant.alias.en_weekday,
					augend.constant.alias.en_weekday_full,
					ordinal_numbers,
					months,
					augend.constant.alias.bool,
					augend.constant.alias.Bool,
					logical_alias,
				},
				typescript = {
					augend.constant.new({ elements = { "let", "const" } }),
				},
				css = {
					augend.hexcolor.new({ case = "lower" }),
					augend.hexcolor.new({ case = "upper" }),
				},
				markdown = {
					augend.constant.new({ elements = { "[ ]", "[x]" }, word = false, cyclic = true }),
					augend.misc.alias.markdown_header,
				},
				json = {
					augend.semver.alias.semver,
				},
				lua = {
					augend.constant.new({ elements = { "and", "or" }, word = true, cyclic = true }),
				},
				python = {
					augend.constant.new({ elements = { "and", "or" }, word = true, cyclic = true }),
				},
			},
		}
	end,
	config = function(_, opts)
		for name, group in pairs(opts.groups) do
			if name ~= "default" then
				vim.list_extend(group, opts.groups.default)
			end
		end
		require("dial.config").augends:register_group(opts.groups)
		vim.g.dials_by_ft = opts.dials_by_ft
	end,
}
