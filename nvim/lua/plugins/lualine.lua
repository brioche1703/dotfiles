return {
	{
		"nvim-lualine/lualine.nvim",

		opts = function(_, opts)
			opts.options = opts.options or {}
			opts.sections = opts.sections or {}

			opts.options.component_separators = {
				left = "│",
				right = "│",
			}

			opts.options.section_separators = {
				left = "",
				right = "",
			}

			opts.sections.lualine_c = {
				{
					"filename",
					path = 1,
					symbols = {
						modified = " ●",
						readonly = " ",
						unnamed = "[No Name]",
					},
				},
			}

			return opts
		end,
	},
}
