return {
	{
		"saghen/blink.cmp",
		version = "*",
		dependencies = {
			"rafamadriz/friendly-snippets",
		},
		opts = {
			keymap = {
				preset = "default",
				["<Tab>"] = {
					"select_and_accept",
					"fallback",
				},
			},
			appearance = {
				nerd_font_variant = "mono",
			},
			completion = {
				documentation = {
					auto_show = true,
					auto_show_delay_ms = 250,
					window = {
						border = "rounded",
					},
				},
				menu = {
					border = "rounded",
				},
			},
			fuzzy = {
				implementation = "prefer_rust_with_warning",
			},
		},
	},

	{
		"L3MON4D3/LuaSnip",
		dependencies = {
			"rafamadriz/friendly-snippets",
		},
		config = function()
			require("luasnip.loaders.from_vscode").lazy_load()
			require("luasnip.loaders.from_vscode").lazy_load({
				paths = { vim.fn.stdpath("config") .. "/snippets" },
			})
		end,
	},

	{
		"neovim/nvim-lspconfig",
		opts = function(_, opts)
			opts.servers = opts.servers or {}

			opts.servers.basedpyright = vim.tbl_deep_extend("force", opts.servers.basedpyright or {}, {
				enabled = true,
			})
			opts.servers.pyright = vim.tbl_deep_extend("force", opts.servers.pyright or {}, {
				enabled = false,
			})
			opts.servers.cmake = vim.tbl_deep_extend("force", opts.servers.cmake or {}, {
				enabled = true,
			})
			opts.servers.lua_ls = vim.tbl_deep_extend("force", opts.servers.lua_ls or {}, {
				enabled = true,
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
			})

			return opts
		end,
	},

	{
		"mason-org/mason-lspconfig.nvim",
		opts = {
			ensure_installed = {
				"clangd",
				"basedpyright",
				"lua_ls",
				"cmake",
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
				"stylua",
				"ruff",
			},
		},
	},

	{
		"stevearc/conform.nvim",
		keys = {
			{
				"<leader>f",
				function()
					require("conform").format({
						async = true,
						lsp_format = "fallback",
					})
				end,
				mode = { "n", "v" },
				desc = "Format file",
			},
		},
		opts = {
			formatters_by_ft = {
				c = { "clang_format" },
				cpp = { "clang_format" },
				python = { "ruff_format" },
				lua = { "stylua" },
			},
		},
	},

	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = ":TSUpdate",
		lazy = false,
		opts = {
			ensure_installed = {
				"bash",
				"c",
				"cmake",
				"cpp",
				"json",
				"lua",
				"markdown",
				"markdown_inline",
				"python",
				"vim",
				"vimdoc",
				"yaml",
			},
		},
		config = function()
			vim.api.nvim_create_autocmd("FileType", {
				callback = function()
					pcall(vim.treesitter.start)
				end,
			})
		end,
	},
}
