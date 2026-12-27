local M = {}

function M.setup()
    require("nvim-treesitter-textobjects").setup({
        select = {
            lookahead = true,
            selection_modes = {
                ["@function.outer"] = "V",
                ["@class.outer"] = "V",
                ["@parameter.outer"] = "v",
            },
        },
        move = { set_jumps = true },
    })

    local map = vim.keymap.set
    local select = require("nvim-treesitter-textobjects.select")
    local move = require("nvim-treesitter-textobjects.move")
    local swap = require("nvim-treesitter-textobjects.swap")
    local rep = require("nvim-treesitter-textobjects.repeatable_move")

    for key, name in pairs({ f = "function", c = "class", a = "parameter" }) do
        for prefix, part in pairs({ a = "outer", i = "inner" }) do
            local query = "@" .. name .. "." .. part
            map({ "x", "o" }, prefix .. key, function()
                select.select_textobject(query, "textobjects")
            end, { desc = "Select " .. query })
        end
    end

    local function map_move(lhs, fn, query)
        map({ "n", "x", "o" }, lhs, function()
            -- Keep the built-in "next/previous change" in diff mode
            if vim.wo.diff and (lhs == "]c" or lhs == "[c") then
                vim.cmd.normal({ lhs, bang = true })
            else
                move[fn](query, "textobjects")
            end
        end, { desc = fn .. " " .. query })
    end

    local targets = {
        f = "@function.outer",
        c = "@class.outer",
        a = "@parameter.inner",
    }
    for key, query in pairs(targets) do
        map_move("]" .. key, "goto_next_start", query)
        map_move("[" .. key, "goto_previous_start", query)
        map_move("]" .. key:upper(), "goto_next_end", query)
        map_move("[" .. key:upper(), "goto_previous_end", query)
    end

    map("n", "<leader>sn", function()
        swap.swap_next("@parameter.inner")
    end, { desc = "Swap with next parameter" })
    map("n", "<leader>sp", function()
        swap.swap_previous("@parameter.inner")
    end, { desc = "Swap with previous parameter" })

    -- ; and , repeat the moves above as well as f/F/t/T
    map({ "n", "x", "o" }, ";", rep.repeat_last_move)
    map({ "n", "x", "o" }, ",", rep.repeat_last_move_opposite)
    for _, key in ipairs({ "f", "F", "t", "T" }) do
        map({ "n", "x", "o" }, key, rep["builtin_" .. key .. "_expr"], { expr = true })
    end
end

return M
