return {
	{
		"folke/snacks.nvim",
		priority = 1000,
		lazy = false,

		opts = {
			dashboard = {
				enabled = true,

				preset = {
					header = [[
███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗
████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║
██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║
██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║
██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║
╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝     ╚═╝
          ]],

					keys = {
						{
							icon = "󰃭 ",
							key = "d",
							desc = "Today's note",
							action = function()
								require("config.notes").daily()
							end,
						},
						{
							icon = "󰄬 ",
							key = "t",
							desc = "Tasks",
							action = function()
								require("config.notes").tasks()
							end,
						},
						{
							icon = "󰈞 ",
							key = "n",
							desc = "Find notes",
							action = function()
								require("config.notes").find()
							end,
						},
						{
							icon = " ",
							key = "f",
							desc = "Find files",
							action = ":Telescope find_files",
						},
						{
							icon = " ",
							key = "r",
							desc = "Recent files",
							action = ":Telescope oldfiles",
						},
						{
							icon = "󰱼 ",
							key = "g",
							desc = "Search text",
							action = ":Telescope live_grep",
						},
						{
							icon = " ",
							key = "c",
							desc = "Neovim config",
							action = function()
								vim.cmd("cd " .. vim.fn.stdpath("config"))
								require("telescope.builtin").find_files()
							end,
						},
						{
							icon = "󰒲 ",
							key = "l",
							desc = "Lazy plugins",
							action = ":Lazy",
						},
						{
							icon = " ",
							key = "q",
							desc = "Quit",
							action = ":qa",
						},
					},
				},

				sections = {
					{ section = "header" },
					{ section = "keys", gap = 1, padding = 1 },
					{
						icon = " ",
						title = "Recent Files",
						section = "recent_files",
						indent = 2,
						padding = 1,
					},
					{ section = "startup" },
				},
			},
		},
	},
}
