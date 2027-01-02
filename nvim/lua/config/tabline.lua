function _G.my_tabline()
    local out = {}
    local current = vim.api.nvim_get_current_tabpage()

    for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
        -- Use the custom name, otherwise the active file's name
        local name = vim.t[tab].name
        if not name or name == '' then
            local win = vim.api.nvim_tabpage_get_win(tab)
            local buf = vim.api.nvim_win_get_buf(win)
            name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ':t')
        end
        if name == '' then
            name = '[No Name]'
        end
        name = name:gsub('%%', '%%%%')

        -- Mark the tab if any file in it is unsaved
        local modified = ''
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
            local bo = vim.bo[vim.api.nvim_win_get_buf(win)]
            if bo.buftype == '' and bo.modified then
                modified = ' +'
            end
        end

        -- Mark tabs opened by the zoom toggle (<leader>wz)
        local zoomed = vim.t[tab].zoom_origin and ' [Z]' or ''

        local hl = tab == current and '%#TabLineSel#' or '%#TabLine#'
        out[#out + 1] = ('%s%%%dT  %d %s%s%s  '):format(hl, i, i, name, zoomed, modified)
    end

    return table.concat(out) .. '%#TabLineFill#%T'
end

vim.o.tabline = '%!v:lua.my_tabline()'
