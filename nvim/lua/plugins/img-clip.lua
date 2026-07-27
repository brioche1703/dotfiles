return {
	"HakonHarnes/img-clip.nvim",
	event = "VeryLazy",
	opts = {
		default = {
			relative_to_current_file = true,
			dir_path = "attachments",
			prompt_for_file_name = false,
			use_absolute_path = false,
		},
	},

	keys = {
		{
			"<leader>pi",
			"<cmd>PasteImage<CR>",
			desc = "Paste image",
		},
	},
}
