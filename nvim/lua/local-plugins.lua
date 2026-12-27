local dev_path = vim.fn.stdpath('config') .. '/dev/'

return {
    {
        dir = dev_path .. 'hexcolor',
        name = 'hexcolor',
        event = { 'BufReadPost', 'BufNewFile' },
        opts = {
            autoshow = true
        },
        config = function(_, opts)
            require('hexcolor').setup(opts)
        end,
    },
    {
        dir = dev_path .. 'git-status',
        name = 'git-status',
        event = 'BufReadPost',
        opts = {
            autoshow = true
        },
        config = function(_, opts)
            require('git-status').setup(opts)
        end,
    },
    {
        dir = dev_path .. 'scout',
        name = 'scout',
        opts = {
            start_in_search = true,
        },
        config = function(_, opts)
            require('scout').setup(opts)
        end,
    },
    {
        dir = dev_path .. 'greeter',
        name = 'greeter',
        dependencies = { 'scout' },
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
