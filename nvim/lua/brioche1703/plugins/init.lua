vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("Brioche1703ParserUpdates", { clear = true }),
	callback = function(event)
		if event.data.spec.name == "nvim-treesitter" and event.data.kind ~= "delete" then
			vim.schedule(function()
				vim.cmd.TSUpdate()
			end)
		end
	end,
})

vim.pack.add({
	"https://github.com/lewis6991/gitsigns.nvim",
	{ src = "https://github.com/craftzdog/mini.diff", version = "feat/grouping" },
	"https://github.com/esmuellert/codediff.nvim",
	"https://github.com/linrongbin16/gitlinker.nvim",
	"https://github.com/zbirenbaum/copilot.lua",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/nvim-mini/mini.pairs",
	"https://github.com/rafamadriz/friendly-snippets",
	{ src = "https://github.com/Saghen/blink.cmp", version = vim.version.range("^1") },
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/p00f/clangd_extensions.nvim",
	"https://github.com/sektant1/clanger.nvim",
	"https://github.com/nvim-lua/plenary.nvim",
	"https://github.com/Civitasv/cmake-tools.nvim",
	"https://github.com/mfussenegger/nvim-dap",
	"https://github.com/nvim-neotest/nvim-nio",
	"https://github.com/nvim-neotest/neotest",
	"https://github.com/alfaix/neotest-gtest",
	"https://github.com/rcarriga/nvim-dap-ui",
	"https://github.com/theHamsta/nvim-dap-virtual-text",
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/brenoprata10/nvim-highlight-colors",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects", version = "main" },
	"https://github.com/nvim-treesitter/nvim-treesitter-context",
	"https://github.com/stevearc/oil.nvim",
	"https://github.com/folke/flash.nvim",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/b0o/incline.nvim",
	"https://github.com/nvim-lualine/lualine.nvim",
	"https://github.com/nvim-mini/mini.icons",
	"https://github.com/folke/which-key.nvim",
	"https://github.com/craftzdog/solarized-osaka.nvim",
	"https://github.com/rachartier/tiny-cmdline.nvim",
})

require("brioche1703.plugins.ui")
require("brioche1703.plugins.navigation")
require("brioche1703.plugins.syntax")
require("brioche1703.plugins.completion")
require("brioche1703.plugins.lsp")
require("brioche1703.plugins.formatting")
require("brioche1703.plugins.cmake")
require("brioche1703.plugins.debug")
require("brioche1703.plugins.testing")
require("brioche1703.plugins.git")
require("brioche1703.plugins.keymaps")

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "cpp", "cpp.doxygen" },
	callback = function(event)
		require("brioche1703.cpp_generate").attach(event.buf)
		require("brioche1703.cpp_run").attach(event.buf)
	end,
})
