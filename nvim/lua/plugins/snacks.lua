return {
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,

		opts = {
			explorer = {
				enabled = true,
			},

			picker = {
				layout = {
					preset = "ivy",
				},
			},

			image = {
				enabled = true,
				force = true,

				doc = {
					enabled = true,
					inline = false,
					float = true,
				},
			},
		},

		keys = {
			{
				"<leader>ih",
				function()
					Snacks.image.hover()
				end,
				desc = "Hover image",
			},
		},
	},
}
