local core = require('git-status.core')

local M = {}

function M.setup()
    vim.api.nvim_create_user_command('GitRefresh', function()
        core.refresh_git_signs()
    end, {})
    vim.api.nvim_create_user_command('GitToggle', function()
        core.toggle_git_signs()
    end, {})
end

return M
