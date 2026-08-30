-- This file contains non-plugin rebindgs. Other rebinds live either at plugin config files or at snacks/keys directory

-- wrapper function
local function map(modes, key, action, opts)
	local default_opts = { silent = true, noremap = true }

	-- merge tables, user opts override defaults
	local final_opts = vim.tbl_extend("force", default_opts, opts or {})
	vim.keymap.set(modes, key, action, final_opts)
end

-- this one is acutally good. C-^ is usefull but it's located at a very weird place. This one solves it completely
map({ "n", "x" }, "<C-b>", "<C-^>", { desc = "switch to previuos buffer" })
map("i", "<C-b>", "<Esc><C-^>", { desc = "switch to previuos buffer" })

-- moving lines in n and v modes. this one is real good.
map("n", "<C-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move Down" })
map("n", "<C-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move Up" })
map("v", "<C-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move Down" })
map("v", "<C-k>", ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv", { desc = "Move Up" })

-- this is the same thing but my older version. i stil. don't know which one to keep
map("x", "J", ":m '>+1<CR>gv=gv")
map("x", "K", ":m '<-2<CR>gv=gv")

-- This seriously just have to be the default
map("x", ">", ">gv")
map("x", "<", "<gv")

-- join lines without moving the cursor and without marks
map("n", "J", function()
	local pos = vim.api.nvim_win_get_cursor(0)
	vim.cmd("normal! J")
	vim.api.nvim_win_set_cursor(0, pos)
end, { desc = "Join lines and stay in place" })

-- indent whole buffer
map("n", "<leader>=", function()
	local view = vim.fn.winsaveview()
	vim.cmd("normal! gg=G")
	vim.fn.winrestview(view)
end, { desc = "Reindent whole file and keep cursor" })

-- execute stuff
map("n", "<leader>X", ":!chmod +x %<CR>", { silent = false, desc = "Make executable" })

-- delete current file (with confirmation) still working on that one
map("n", "<leader>fD", function()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" then
		vim.notify("No file to delete", vim.log.levels.WARN)
		return
	end
	local choice = vim.fn.confirm("Delete " .. vim.fn.fnamemodify(file, ":~:.") .. "?", "&Yes\n&No", 2)
	if choice ~= 1 then
		return
	end
	local ok, err = pcall(vim.fn.delete, file)
	if not ok or err == -1 then
		vim.notify("Failed to delete file", vim.log.levels.ERROR)
		return
	end
	require("snacks").bufdelete({ force = true })
	vim.notify("Deleted " .. vim.fn.fnamemodify(file, ":~:."), vim.log.levels.INFO)
end, { desc = "Delete current file (confirm)" })

-- resizin
map("n", "<M-Up>", ":resize -2<CR>", { desc = "Decrease height" })
map("n", "<M-Down>", ":resize +2<CR>", { desc = "Increase height" })
map("n", "<M-Right>", ":vertical resize -5<CR>", { desc = "Decrease width" })
map("n", "<M-Left>", ":vertical resize +5<CR>", { desc = "Increase width" })

-- make it similar to emacs org
map("n", "<Tab>", "za")
map("n", "<S-Tab>", "zA")
map("n", "<C-i>", "<C-i>", { desc = "Jumplist forward" })
map("n", "<C-o>", "<C-o>", { desc = "Jumplist backward" })

-- simpler write and quit
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })
map({ "n", "v", "i" }, "<C-q>", "<Cmd>q<Cr>", { desc = "Close window" })

-- escape disable search-highlight
map("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- recentering viewport after actions
map({ "n", "x", "o" }, "<C-d>", "<C-d>zz")
map({ "n", "x", "o" }, "<C-u>", "<C-u>zz")

-- better up and down
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, desc = "Down" })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, desc = "Up" })

-- directory-aware mark jump (oil dir marks for uppercase, normal for rest)
map("n", "'", function()
	require("utils.dir_marks").jump_mark()
end, { desc = "Jump to mark (dir-aware)" })

-- better n, N
map("n", "n", "'Nn'[v:searchforward].'zvzz'", { expr = true, desc = "Next Search Result" })
map({ "x", "o" }, "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zvzz'", { expr = true, desc = "Prev Search Result" })
map({ "x", "o" }, "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })

---------------
---- TESTS ----
---------------
-- this section is about some questioable bindings that i'm still testing out

-- NOTE: after a while of testing i just couldn't get used to it. so instead i rely on $ _
-- map({ "x", "n", "o" }, "H", "_", { desc = "Begging of the line" })
-- map({ "x", "n", "o" }, "L", "g_", { desc = "End of the line" })

-- NOTE: this one was a test and it failed. C-c as esc isn't comfy
-- map("i", "<C-c>", "<Esc>", { desc = "switch to previuos buffer" })

-- This one is questionable to this day
map({ "n", "v" }, "M", "zz", { desc = "center the screen" })

-- i just don't think i can get used to this. it suposed to put a blank line below you and not leave normal mode but idk
vim.keymap.set("n", "<leader>o", function()
	vim.fn.append(vim.fn.line("."), vim.fn["repeat"]({ "" }, vim.v.count1))
end, { desc = "Blank line below (stay put)" })

vim.keymap.set("n", "<leader>O", function()
	vim.fn.append(vim.fn.line(".") - 1, vim.fn["repeat"]({ "" }, vim.v.count1))
end, { desc = "Blank line above (stay put)" })

-- NOTE: this has been removed due to me discovering <C-w>s / <C-w>v
-- map("n", "<leader>-", ":split<Cr>", { desc = "Horizontal split" })
-- map("n", "<leader>|", ":vsplit<Cr>", { desc = "Vertical split" })

-- NOTE: stopped using this, cause there is IncRename that does it better
-- map("n", "<leader>S", ":%s/<<C-r><C-w>>/<C-r><C-w>/gI<Left><Left><Left>", { silent = false, desc = "Substitute word" })
-- map("v", "<leader>S", ':%s/<C-r>"/<C-r>"/gI<Left><Left><Left>', { silent = false, desc = "Substitute selection" })

-- NOTE: this is now default: macro replay
-- map("n", "Q", "@q", { desc = "Replay macro q" })
