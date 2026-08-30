return {
    --stylua: ignore start
    { "<leader>un", function() Snacks.notifier.hide() end,                                                                                desc = "Dismiss All Notifications" },
    { "<leader>us", function() Snacks.toggle.option("spell", { name = "Spelling" }):toggle() end,                                         desc = "Toggle Spelling" },
    { "<leader>ud", function() Snacks.toggle.diagnostics():toggle() end,                                                                  desc = "Toggle Diagnostics" },
    { "<leader>ul", function() Snacks.toggle.line_number():toggle() end,                                                                  desc = "Toggle Line Number" },
    { "<leader>uT", function() Snacks.toggle.treesitter():toggle() end,                                                                   desc = "Toggle Treesitter" },
    { "<leader>ub", function() Snacks.toggle.option("background", { off = "light", on = "dark", name = "Dark Background" }):toggle() end, desc = "Toggle Background" },
    { "<leader>uS", function() Snacks.toggle.scroll():toggle() end,                                                                       desc = "Toggle Scroll" },
    {
        "<leader>uc",
        function()
            Snacks.toggle.option("conceallevel", {
                off = 0,
                on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2,
                name = "Conceal Level",
            }):toggle()
        end,
        desc = "Toggle Conceal Level",
    },
    { "<leader>uA", function()
        Snacks.toggle.option("showtabline", {
            off = 0,
            on = vim.o.showtabline > 0 and vim.o.showtabline or 2,
            name = "Tabline",
        }):toggle()
    end,
        desc = "Toggle Tabline",
    },
    { "<leader>ui", function()
        Snacks.toggle({
            name = "Image",
            get = function() return Snacks.config.image.enabled end,
            set = function(v) Snacks.config.image.enabled = v end,
        }):toggle()
    end, desc = "Toggle Image" },
    { "<leader>uh", function() Snacks.toggle.inlay_hints():toggle() end, desc = "Toggle Inlay Hints" },
    -- Statusline + cmdline share one flag, see utils/transparency.lua
    { "<leader>uo", function()
        local transparency = require("utils.transparency")
        Snacks.toggle({
            name = "Transparent Bars",
            get = function() return transparency.enabled end,
            set = function(v) transparency.set(v) end,
        }):toggle()
    end, desc = "Toggle Transparent Statusline/Cmdline" },
-- toggle wrap
    { "<leader>uw", function() vim.opt.wrap = not vim.opt.wrap:get() end, desc = "Toggle wrap" },
    { "<leader>ux", function()
        Snacks.toggle({
            name = "Virtual Text",
            get = function() return vim.diagnostic.config().virtual_text ~= false end,
            set = function(v)
                local c = vim.diagnostic.config() or {}
                c.virtual_text = v and { spacing = 4, source = "if_many", prefix = "●" } or false
                vim.diagnostic.config(c)
            end,
        }):toggle()
    end, desc = "Toggle Diagnostic Virtual Text" },
    { "<leader>uX", function()
        Snacks.toggle({
            name = "Virtual Lines",
            get = function() return vim.diagnostic.config().virtual_lines ~= false end,
            set = function(v)
                local c = vim.diagnostic.config() or {}
                c.virtual_lines = v and { current_line = true } or false
                vim.diagnostic.config(c)
            end,
        }):toggle()
    end, desc = "Toggle Diagnostic Virtual Lines" },
    { "<leader>Dpp", function() Snacks.toggle.profiler():toggle() end, desc = "Toggle Profiler" },
    { "<leader>Dph", function() Snacks.toggle.profiler_highlights():toggle() end, desc = "Toggle Profiler Highlights" },
	--stylua: ignore end
}
