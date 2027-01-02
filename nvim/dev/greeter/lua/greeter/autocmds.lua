local M = {}

function M.setup(buf, redraw)
    vim.api.nvim_create_autocmd('CursorMoved', {
        buffer = buf,
        callback = function()
            vim.api.nvim_win_set_cursor(0, { 1, 0 })
        end,
    })

    vim.api.nvim_create_autocmd({ 'VimResized', 'WinResized' }, {
        group = vim.api.nvim_create_augroup('GreeterResize', { clear = true }),
        callback = function()
            if not vim.api.nvim_buf_is_valid(buf) then return true end
            redraw()
        end,
    })
end

return M
