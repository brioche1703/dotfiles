return {
    {
        "mason-org/mason.nvim",
        opts = {},
    },

    {
        "neovim/nvim-lspconfig",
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

            automatic_enable = false,
        },

        config = function(_, opts)
            require("mason-lspconfig").setup(opts)

            local capabilities =
                require("blink.cmp").get_lsp_capabilities()

            local servers = {
                clangd = {},
                basedpyright = {},
                cmake = {},

                lua_ls = {
                    settings = {
                        Lua = {
                            diagnostics = {
                                globals = {
                                    "vim",
                                },
                            },

                            workspace = {
                                checkThirdParty = false,
                            },
                        },
                    },
                },
            }

            for server, config in pairs(servers) do
                config.capabilities = capabilities

                vim.lsp.config(server, config)
                vim.lsp.enable(server)
            end
        end,
    },

    {
        "WhoIsSethDaniel/mason-tool-installer.nvim",

        dependencies = {
            "mason-org/mason.nvim",
        },

        opts = {
            ensure_installed = {
                "clang-format",
                "stylua",
                "ruff",
            },
        },
    },
}
