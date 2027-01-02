local M = {}

function M.setup()
    require("nvim-treesitter").install({
        "bash", "c", "cpp", "css", "diff",
        "glsl", "html", "javascript", "jsdoc", "json",
        "lua", "luadoc", "markdown", "markdown_inline",
        "python", "query", "regex", "ron", "rust", "toml",
        "tsx", "typescript", "vim", "vimdoc", "yaml",
    })

    vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
        callback = function(args)
            pcall(vim.treesitter.start, args.buf)
        end,
    })

    vim.opt.foldmethod = "expr"
    vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.opt.foldenable = false
end

return M
