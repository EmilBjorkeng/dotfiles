local map = vim.keymap.set

-- Clipboard ('x' instead of 'v', so snippet fields in select mode are unaffected)
map('x', '<C-c>', '"+y', { silent = true, desc = 'Copy to clipboard' })
map('x', '<C-x>', '"+d', { silent = true, desc = 'Cut to clipboard' })

-- Indenting
map('x', '<TAB>', '>gv', { silent = true, desc = 'Indent selection' })
map('x', '<S-TAB>', '<gv', { silent = true, desc = 'Outdent selection' })

-- Navigation (Telescope)
map('n', '<leader>ff', '<cmd>Telescope find_files<cr>', { desc = 'Find file' })
map('n', '<leader>fg', '<cmd>Telescope live_grep<cr>', { desc = 'Find in files (grep)' })
map('n', '<leader>fo', '<cmd>Telescope oldfiles<cr>', { desc = 'Find old files' })
map('n', '<leader>fb', '<cmd>Telescope buffers<cr>', { desc = 'Find buffer' })
map('n', '<leader>fr', '<cmd>Telescope resume<cr>', { desc = 'Resume last search' })
map('n', '<leader>fk', '<cmd>Telescope keymaps<cr>', { desc = 'Search keymaps' })
map('n', '<leader><leader>', '<cmd>Telescope buffers<cr>', { desc = 'Switch buffer' })

-- Windows
map('n', '<leader>wv', '<cmd>vsplit<cr>', { desc = 'Split vertically' })
map('n', '<leader>ws', '<cmd>split<cr>', { desc = 'Split horizontally' })
map('n', '<leader>wc', '<cmd>close<cr>', { desc = 'Close window' })
map('n', '<leader>wo', '<cmd>only<cr>', { desc = 'Close other windows' })
map('n', '<leader>w=', '<C-w>=', { desc = 'Equalise windows' })
map('n', '<leader>wx', '<C-w>x', { desc = 'Swap with next window' })

map('n', '<leader>wz', function()
    local origin = vim.t.zoom_origin

    if origin then
        -- Zoomed: close this tab and return to the original split
        local buf = vim.api.nvim_get_current_buf()
        local view = vim.fn.winsaveview()
        vim.cmd('tabclose')
        if vim.api.nvim_win_is_valid(origin) then
            vim.api.nvim_set_current_win(origin)
            if vim.api.nvim_get_current_buf() == buf then
                vim.fn.winrestview(view)
            end
        end
    else
        -- Not zoomed: open the current buffer in its own tab
        origin = vim.api.nvim_get_current_win()
        vim.cmd('tab split')
        vim.t.zoom_origin = origin
    end
end, { desc = 'Toggle window zoom' })

map('n', '<C-h>', '<C-w>h', { desc = 'Window left' })
map('n', '<C-j>', '<C-w>j', { desc = 'Window down' })
map('n', '<C-k>', '<C-w>k', { desc = 'Window up' })
map('n', '<C-l>', '<C-w>l', { desc = 'Window right' })

map('n', '<C-Up>', '<cmd>resize +2<cr>', { desc = 'Taller window' })
map('n', '<C-Down>', '<cmd>resize -2<cr>', { desc = 'Shorter window' })
map('n', '<C-Left>', '<cmd>vertical resize -2<cr>', { desc = 'Narrower window' })
map('n', '<C-Right>', '<cmd>vertical resize +2<cr>', { desc = 'Wider window' })

-- Tabs
map('n', '<leader>tn', '<cmd>tab split<cr>', { desc = 'New tab with current file' })
map('n', '<leader>tc', '<cmd>tabclose<cr>', { desc = 'Close tab' })
map('n', '<S-l>', 'gt', { desc = 'Next tab' })
map('n', '<S-h>', 'gT', { desc = 'Previous tab' })

map('n', '<leader>tr', function()
    vim.ui.input({ prompt = 'Tab name: ', default = vim.t.name }, function(name)
        if name then
            vim.t.name = name
            vim.cmd.redrawtabline()
        end
    end)
end, { desc = 'Rename tab' })

for i = 1, 9 do
    map('n', '<leader>' .. i, i .. 'gt', { desc = 'Go to tab ' .. i })
end

-- Searching
map('n', '<Esc>', '<cmd>nohlsearch<cr><Esc>', { desc = 'Clear search highlight' })

-- Commenting
for _, key in ipairs({ '<C-7>', '<C-_>' }) do
    map('n', key, 'gcc', { remap = true, desc = 'Toggle comment' })
    map('x', key, 'gc', { remap = true, desc = 'Toggle comment' })
end
