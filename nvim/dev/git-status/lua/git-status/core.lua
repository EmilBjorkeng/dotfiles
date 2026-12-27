local diff = require('git-status.diff')

local M = {}

local git_signs_group = vim.api.nvim_create_augroup('GitSignsDynamic', { clear = true })
local enabled = false

local git_signs = {
    added = '+',
    modified = '~',
    deleted = '-',

    deleted_added = '+-',
    deleted_modified = '~-',
}

local sign_priority = 15

local severity_map = {
    [1] = 'ERROR',
    [2] = 'WARN',
    [3] = 'INFO',
    [4] = 'HINT',
}

local function get_combined_sign(bufnr, line_num, status)
    local sign_name = 'GitLine' .. status:gsub('^%l', string.upper)

    -- Lowest number is the most severe
    local worst
    for _, d in ipairs(vim.diagnostic.get(bufnr, { lnum = line_num - 1 })) do
        if not worst or d.severity < worst then worst = d.severity end
    end

    return worst and (sign_name .. '_' .. severity_map[worst]) or sign_name
end

function M.clear_git_signs(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    vim.fn.sign_unplace('git_lines', { buffer = bufnr })
end

function M.update_git_signs(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    if not vim.api.nvim_buf_is_loaded(bufnr) then return end

    M.clear_git_signs(bufnr)
    for line_num, status in pairs(diff.get_git_diff(bufnr)) do
        local sign_name = get_combined_sign(bufnr, line_num, status)
        vim.fn.sign_place(0, 'git_lines', sign_name, bufnr, { lnum = line_num, priority = sign_priority })
    end
end

-- Also asks git for its version again
function M.refresh_git_signs(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    diff.refresh_base(bufnr)
    M.update_git_signs(bufnr)
end

function M.define_combined_signs()
    for git_status, symbol in pairs(git_signs) do
        local sign_name = 'GitLine' .. git_status:gsub('^%l', string.upper)

        -- Pure git signs
        local highlight = 'DiffChange'
        if git_status == 'added' then
            highlight = 'DiffAdd'
        elseif git_status:find('^deleted') then
            highlight = 'DiffDelete'
        end
        vim.fn.sign_define(sign_name, { text = symbol, texthl = highlight })

        -- Combined git + LSP: same symbol, coloured by severity
        for _, severity in ipairs(severity_map) do
            vim.fn.sign_define(sign_name .. '_' .. severity, {
                text = symbol,
                texthl = 'DiagnosticSign' .. severity:sub(1, 1) .. severity:sub(2):lower(),
            })
        end
    end
end

function M.enable_git_status()
    enabled = true
    vim.api.nvim_clear_autocmds({ group = git_signs_group })

    local function on(events, callback)
        vim.api.nvim_create_autocmd(events, {
            group = git_signs_group,
            callback = function(args) callback(args.buf) end,
        })
    end

    -- Clear on typing (Same effect as LSP)
    -- Makes it less distracting when typing
    on('TextChangedI', M.clear_git_signs)

    -- The text changed, but git's version is the same
    on({ 'InsertLeave', 'TextChanged' }, M.update_git_signs)

    -- Git's version may have changed, so fetch it again
    on({ 'BufEnter', 'BufWritePost', 'FocusGained' }, M.refresh_git_signs)

    on('BufWipeout', diff.forget)

    -- Update when LSP updates (to get the correct combinations)
    on('DiagnosticChanged', function(bufnr)
        if vim.fn.mode() ~= 'i' then
            M.update_git_signs(bufnr)
        end
    end)

    M.refresh_git_signs()
end

function M.disable_git_status()
    enabled = false
    vim.api.nvim_clear_autocmds({ group = git_signs_group })
    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
        M.clear_git_signs(bufnr)
    end
end

function M.toggle_git_signs()
    if enabled then
        M.disable_git_status()
        print('Git status disabled')
    else
        M.enable_git_status()
        print('Git status enabled')
    end
end

return M
