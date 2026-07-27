return {
	{
		"epwalsh/obsidian.nvim",
		version = "*",

		cmd = {
			"ObsidianToday",
			"ObsidianNew",
			"ObsidianSearch",
			"ObsidianQuickSwitch",
			"ObsidianOpen",
			"ObsidianFollowLink",
			"ObsidianBacklinks",
			"ObsidianTemplate",
			"ObsidianNewFromTemplate",
		},

		ft = { "markdown" },

		dependencies = {
			"nvim-lua/plenary.nvim",
		},

		opts = {
			workspaces = {
				{
					name = "notes",
					path = "~/Dev/Notes",
				},
			},

			daily_notes = {
				folder = "Daily",
				date_format = "%Y-%m-%d",
				alias_format = "%B %d, %Y",
				default_tags = { "daily-notes" },
				template = "daily.md",
			},

			templates = {
				folder = "Templates",
				date_format = "%Y-%m-%d",
				time_format = "%H:%M",
			},

			completion = {
				nvim_cmp = false,
				blink = true,
				min_chars = 2,
			},

			wiki_link_func = "prepend_note_id",

			ui = {
				enable = false,
			},
		},
	},
}
