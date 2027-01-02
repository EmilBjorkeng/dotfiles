local dev_path = vim.fn.stdpath('config') .. '/dev/'

return {
    {
        dir = dev_path .. 'greeter',
        name = 'greeter',
        dependencies = { 'nvim-telescope/telescope.nvim' },
        config = function()
            require('greeter').setup()
        end,
    },
    {
        dir = dev_path .. 'keylist',
        name = 'keylist',
        cmd = 'Keys',
        config = function()
            require('keylist').setup()
        end,
    },
}
