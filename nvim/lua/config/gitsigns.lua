local M = {}


local signs = {
    add          = { text = "▎" },
    change       = { text = "▎" },
    delete       = { text = "▁" },
    topdelete    = { text = "▔" },
    changedelete = { text = "~" },
}

local function set_colours()
    vim.api.nvim_set_hl(0, "GitSignsAdd",    { fg = "#3fdc5a" })
    vim.api.nvim_set_hl(0, "GitSignsChange", { fg = "#4da6ff" })
    vim.api.nvim_set_hl(0, "GitSignsDelete", { fg = "#ff5555" })
end

local function on_attach(buf)
    local gs = require("gitsigns")

    local function map(keys, action, desc)
        vim.keymap.set("n", keys, action, { buffer = buf, desc = desc })
    end

    map("<leader>hn", function() gs.nav_hunk("next") end, "Next hunk")
    map("<leader>hN", function() gs.nav_hunk("prev") end, "Previous hunk")
    map("<leader>hp", gs.preview_hunk_inline, "Preview hunk")
    map("<leader>hs", gs.stage_hunk, "Stage/unstage hunk")
    map("<leader>hr", gs.reset_hunk, "Reset hunk")
    map("<leader>hb", function() gs.blame_line({ full = true }) end, "Blame line")
    map("<leader>hd", gs.diffthis, "Diff file")
end

function M.setup()
    set_colours()
    vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("GitSignsColours", { clear = true }),
        callback = set_colours,
    })

    require("gitsigns").setup({
        signs = vim.tbl_extend("force", signs, {
            untracked = { text = "┆" },
        }),
        signs_staged = signs,
        on_attach = on_attach,
    })
end

return M
