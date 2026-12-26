local M = {}

local servers = {
    "lua_ls", "clangd", "pyright",
    "rust_analyzer", "html", "cssls",
    "ts_ls", "jsonls", "bashls",
    "marksman", "taplo",
}

local ts_inlay_hints = {
    includeInlayParameterNameHints         = "all",
    includeInlayFunctionParameterTypeHints = true,
}

local overrides = {
    lua_ls = {
        settings = {
            Lua = {
                runtime = { version = "LuaJIT" },
                workspace = {
                    checkThirdParty = false,
                    library = { vim.env.VIMRUNTIME, "${3rd}/luv/library" },
                },
                format = {
                    enable = true,
                    defaultConfig = {
                        indent_style = "space",
                        indent_size  = "4",
                        quote_style  = "single",
                    },
                },
                hint = { arrayIndex = 'Disable' },
                telemetry = { enable = false },
            },
        },
    },
    clangd = {
        cmd = {
            "clangd",
            "--background-index",
            "--clang-tidy",
            "--completion-style=detailed",
            "--header-insertion=never",
        },
    },
    pyright = {
        settings = {
            python = { analysis = { typeCheckingMode = "basic" } },
        },
    },
    rust_analyzer = {
        settings = {
            ["rust-analyzer"] = {
                check = { command = "clippy" },
                cargo = { features = "all" },
                hover = {
                    show = {
                        fields = 20,
                        enumVariants = 20,
                    },
                },
                inlayHints = {
                    bindingModeHints       = { enable = true },
                    closureReturnTypeHints = { enable = "always" },
                },
                imports = {
                    granularity = { group = "module" },
                    prefix      = "plain",
                },
            },
        },
    },
    ts_ls = {
        settings = {
            typescript = { inlayHints = ts_inlay_hints },
            javascript = { inlayHints = ts_inlay_hints },
        },
    },
    jsonls = {
        settings = { json = { validate = { enable = true } } },
    },
    taplo = {
        settings = {
            evenBetterToml = {
                schema = {
                    enabled  = true,
                    catalogs = { "https://www.schemastore.org/api/json/catalog.json" },
                },
                formatter = {
                    indentString       = "    ",
                    alignEntries       = false,
                    alignComments      = true,
                    arrayTrailingComma = true,
                    columnWidth        = 80,
                    reorderKeys        = false,
                },
            },
        },
    },
}

local available = {}

local function on_attach(args)
    local bufnr = args.buf
    local client = vim.lsp.get_client_by_id(args.data.client_id)

    local function map(lhs, rhs, desc)
        vim.keymap.set("n", lhs, rhs, {
            buffer = bufnr,
            silent = true,
            desc = "LSP: " .. desc,
        })
    end

    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("K", function()
        vim.lsp.buf.hover({ border = "rounded" })
    end, "Hover documentation")
    map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("<leader>e", vim.diagnostic.open_float, "Show diagnostic")
    map("<leader>q", vim.diagnostic.setloclist, "Diagnostics to location list")

    if client and client:supports_method("textDocument/inlayHint") then
        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
        map("<leader>ih", function()
            local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
            vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
        end, "Toggle inlay hints")
    end

    vim.lsp.document_color.enable(false, { bufnr = bufnr })
end

local function enable_servers()
    local missing = {}
    available = {}

    for _, server in ipairs(servers) do
        if overrides[server] then
            vim.lsp.config(server, overrides[server])
        end

        local config = vim.lsp.config[server]
        local cmd = config and config.cmd
        local not_installed = type(cmd) == "table"
            and vim.fn.executable(cmd[1]) == 0

        if not cmd or not_installed then
            table.insert(missing, server)
        else
            table.insert(available, server)
        end
    end

    vim.lsp.enable(available)

    if #missing > 0 then
        vim.notify(
            "LSP servers not available: " .. table.concat(missing, ", "),
            vim.log.levels.WARN
        )
    end
end

local function restart_servers()
    local clients = vim.tbl_filter(function(client)
        return vim.tbl_contains(available, client.name)
    end, vim.lsp.get_clients())

    vim.lsp.enable(available, false)

    local stopped = vim.wait(5000, function()
        return vim.iter(clients):all(function(client)
            return client:is_stopped()
        end)
    end)

    if not stopped then
        vim.notify("Servers did not stop. Try :LspStart shortly.", vim.log.levels.WARN)
        return
    end
    vim.lsp.enable(available)
end

function M.setup()
    vim.lsp.log.set_level(vim.log.levels.ERROR)

    local has_cmp, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
    if has_cmp then
        vim.lsp.config("*", {
            capabilities = cmp_nvim_lsp.default_capabilities(),
        })
    end

    vim.diagnostic.config({
        virtual_text  = true,
        severity_sort = true,
        float = {
            source    = "if_many",
            border    = "rounded",
            focusable = false,
        },
        signs = {
            text = {
                [vim.diagnostic.severity.ERROR] = "E",
                [vim.diagnostic.severity.WARN]  = "W",
                [vim.diagnostic.severity.HINT]  = "H",
                [vim.diagnostic.severity.INFO]  = "I",
            },
        },
    })

    vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
        callback = on_attach,
    })

    local command = vim.api.nvim_create_user_command
    command("LspStart", function() vim.lsp.enable(available) end, {})
    command("LspStop", function() vim.lsp.enable(available, false) end, {})
    command("LspRestart", restart_servers, {})
    command("LspInfo", "checkhealth vim.lsp", {})
    command("LspLog", function()
        vim.cmd.edit(vim.lsp.log.get_filename())
    end, {})

    enable_servers()
end

return M
