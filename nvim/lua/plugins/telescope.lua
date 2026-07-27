return {
	{
		"nvim-telescope/telescope.nvim",
		opts = {
			defaults = {
				prompt_prefix = "󰍉  ",
				selection_caret = " ",
				entry_prefix = "  ",

				layout_strategy = "horizontal",

				layout_config = {
					prompt_position = "top",
					preview_width = 0.58,
				},

				sorting_strategy = "ascending",

				winblend = 10,

				borderchars = {
					"─",
					"│",
					"─",
					"│",
					"╭",
					"╮",
					"╯",
					"╰",
				},
			},
		},
	},
}
