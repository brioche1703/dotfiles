require("mason").setup()
require("mason-tool-installer").setup({
	run_on_start = true,
	auto_update = false,
	ensure_installed = {
		"lua-language-server",
		"vtsls",
		"eslint-lsp",
		"oxlint",
		"tailwindcss-language-server",
		"css-lsp",
		"rust-analyzer",
		"copilot-language-server",
		"prettier",
		"prettierd",
		"oxfmt",
		"stylua",
		"shfmt",
	},
})

vim.lsp.config("*", {
	capabilities = require("blink.cmp").get_lsp_capabilities({
		workspace = {
			fileOperations = { didRename = true, willRename = true },
		},
	}),
})

vim.lsp.enable({ "clangd", "eslint", "oxlint", "lua_ls", "cssls", "vtsls", "tailwindcss", "rust_analyzer" })

local severity = vim.diagnostic.severity
vim.diagnostic.config({
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	virtual_text = { prefix = "●", source = "if_many" },
	signs = {
		text = {
			[severity.ERROR] = MiniIcons.get("lsp", "error"),
			[severity.WARN] = MiniIcons.get("lsp", "warn"),
			[severity.INFO] = MiniIcons.get("lsp", "info"),
			[severity.HINT] = MiniIcons.get("lsp", "hint"),
		},
	},
})
