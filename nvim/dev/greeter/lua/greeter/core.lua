local utils = require('greeter.utils')
local autocmds = require('greeter.autocmds')

local ns_id = vim.api.nvim_create_namespace('greeter')

local M = {}

local mappings = {
    e = ':ene<CR>',
    f = ':Scout Files<CR>',
    q = ':qa<CR>',
}

local menu = {
    { 'New File',   'e', '\u{f15b}' },
    { 'Find File',  'f', '\u{f002}' },
    { 'Quit',       'q', '\u{f011}' },
}
local menu_spacing = 42

function M.set_mappings(buf)
    for k,v in pairs(mappings) do
        vim.api.nvim_buf_set_keymap(buf, 'n', k, v, {
            nowait = true, noremap = true, silent = true
        })
    end
end

local function render(buf, win)
    local top = {}
    local bottom = {}

    -- Ascii
    local ascii, ascii_pad = utils.center_block(utils.ascii)
    vim.list_extend(top, ascii)
    vim.list_extend(top, utils.spacing(6))

    -- Menu
    local menu_lines = {}
    for _, v in ipairs(menu) do
        local name, key, icon = v[1], v[2], v[3] .. '  '
        table.insert(menu_lines,
            icon .. string.format('%-' .. menu_spacing .. 's', name) .. key
        )
        table.insert(menu_lines, '')
    end
    table.remove(menu_lines)
    vim.list_extend(top, (utils.center_block(menu_lines)))

    -- Combine top and bottom with spacing between
    local height = vim.api.nvim_win_get_height(win)
    local lines = vim.list_extend(top, utils.spacing(height - #top - #bottom))
    vim.list_extend(lines, bottom)

    vim.bo[buf].modifiable = true
    vim.api.nvim_buf_clear_namespace(buf, ns_id, 0, -1)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

    -- Color
    for row = 0, #ascii - 1 do
        vim.api.nvim_buf_set_extmark(buf, ns_id, row, ascii_pad, {
            hl_group = 'AsciiColor',
            end_col = #ascii[row + 1],
            hl_eol = true,
        })
    end
    vim.bo[buf].modifiable = false
end

function M.show()
    -- Open a scratch buffer
    vim.cmd('enew')
    local buf = vim.api.nvim_get_current_buf()
    local win = vim.api.nvim_get_current_win()

    vim.bo[buf].buftype = 'nofile'
    vim.bo[buf].swapfile = false
    vim.bo[buf].bufhidden = 'wipe'

    -- Only for this buffer in this window
    local wo = vim.wo[win][0]
    wo.number = false
    wo.relativenumber = false
    wo.signcolumn = 'no'
    wo.foldcolumn = '0'
    wo.cursorline = false
    wo.list = false

    local function redraw()
        for _, w in ipairs(vim.fn.win_findbuf(buf)) do
            -- center_block measures the current window
            vim.api.nvim_win_call(w, function() render(buf, w) end)
        end
    end

    redraw()
    M.set_mappings(buf)
    autocmds.setup(buf, redraw)
end

return M
