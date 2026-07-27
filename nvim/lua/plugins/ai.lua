return {
	{
		"olimorris/codecompanion.nvim",
		version = "^19.0.0",
		dependencies = {
			"nvim-lua/plenary.nvim",
			"nvim-treesitter/nvim-treesitter",
		},
		opts = {
			interactions = {
				cli = {
					agent = "codex",
					agents = {
						codex = {
							cmd = "codex",
							args = {},
							description = "OpenAI Codex CLI",
						},
					},
				},
			},
		},
		keys = {
			{
				"<leader>aa",
				"<cmd>CodeCompanionCLI<cr>",
				desc = "Open Codex",
			},
		},
	},
}
