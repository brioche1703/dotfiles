return {
    {
        "mason-org/mason.nvim",
        opts = {},
    },

    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = {
            "mason-org/mason.nvim",
            "neovim/nvim-lspconfig",
            "saghen/blink.cmp",
        },

        opts = {
            ensure_installed = {
                "clangd",
                "basedpyright",
                "lua_ls",
                "cmake",
            },

            handlers = {
                function(server_name)
                    local capabilities =
                        require("blink.cmp").get_lsp_capabilities()

                    require("lspconfig")[server_name].setup({
                        capabilities = capabilities,
                    })
                end,

                lua_ls = function()
                    local capabilities =
                        require("blink.cmp").get_lsp_capabilities()

                    require("lspconfig").lua_ls.setup({
                        capabilities = capabilities,

                        settings = {
                            Lua = {
                                diagnostics = {
                                    globals = { "vim" },
                                },

                                workspace = {
                                    checkThirdParty = false,
                                },
                            },
                        },
                    })
                end,
            },
        },
    },

    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        dependencies = {
            "mason-org/mason.nvim",
        },

        opts = {
            ensure_installed = {
                "clang-format",
                "ruff",
                "stylua",
            },
        },
    },
}
