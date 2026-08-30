return {
    --stylua: ignore start
    -- git
    { "<leader>gb", function() Snacks.picker.git_branches() end,                   desc = "Git Branches" },
    { "<leader>gl", function() Snacks.picker.git_log({ layout = { preset = "ivy", fullscreen = true}}) end,                        desc = "Git Log" },
    { "<leader>gL", function() Snacks.picker.git_log_line({ layout = { preset = "ivy", fullscreen = true}}) end,                   desc = "Git Log Line" },
    { "<leader>gs", function() Snacks.picker.git_status({ layout = { preset = "ivy", fullscreen = true}}) end,                     desc = "Git Status" },
    { "<leader>gS", function() Snacks.picker.git_stash() end,                      desc = "Git Stash" },
    { "<leader>gd", function() Snacks.picker.git_diff({ layout = { preset = "ivy", fullscreen = true}}) end,                       desc = "Git Diff (Hunks)" },
    { "<leader>gf", function() Snacks.picker.git_log_file() end,                   desc = "Git Log File" },
    -- gh
    { "<leader>gi", function() Snacks.picker.gh_issue() end,                       desc = "GitHub Issues (open)" },
    { "<leader>gI", function() Snacks.picker.gh_issue({ state = "all" }) end,      desc = "GitHub Issues (all)" },
    { "<leader>gp", function() Snacks.picker.gh_pr() end,                          desc = "GitHub Pull Requests (open)" },
    { "<leader>gP", function() Snacks.picker.gh_pr({ state = "all" }) end,         desc = "GitHub Pull Requests (all)" },
    -- browse / lazygit
    { "<leader>gB", function() Snacks.gitbrowse() end,                            desc = "Git Browse",                 mode = { "n", "v" } },
    { "<leader>gg", function() Snacks.lazygit() end,                              desc = "Lazygit" },
    { "<leader>gG", function() Snacks.lazygit({ cwd = vim.fn.expand("%:h") }) end, desc = "Lazygit (cwd)" },
	--stylua: ignore end
}
