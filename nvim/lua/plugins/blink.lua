return {
	{
		"saghen/blink.cmp",
		opts = {
			keymap = {
				preset = "enter",

				["<CR>"] = {
					"select_and_accept",
					"fallback",
				},
			},

			completion = {
				documentation = {
					window = {
						border = "rounded",
					},
				},

				menu = {
					border = "rounded",
				},
			},
		},
	},
}
