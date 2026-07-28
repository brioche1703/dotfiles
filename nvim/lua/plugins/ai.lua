return {
	{
		"olimorris/codecompanion.nvim",
		dependencies = {
			"nvim-lua/plenary.nvim",
		},

		opts = {
			interactions = {
				chat = {
					adapter = "codex",
				},
			},

			adapters = {
				acp = {
					codex = function()
						return require("codecompanion.adapters").extend("codex", {
							defaults = {
								auth_method = "chatgpt",
							},
						})
					end,
				},
			},
		},

		keys = {
			{
				"<leader>ac",
				"<cmd>CodeCompanionChat Toggle<cr>",
				desc = "AI Chat",
			},
			{
				"<leader>aa",
				"<cmd>CodeCompanionActions<cr>",
				desc = "AI Actions",
			},
		},
	},
}
