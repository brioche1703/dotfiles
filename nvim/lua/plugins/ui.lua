local transparent_groups = {
	"Normal",
	"NormalNC",
	"NormalFloat",
	"SignColumn",
	"EndOfBuffer",
	"MsgArea",
	"NeoTreeNormal",
	"NeoTreeNormalNC",
	"SnacksExplorerNormal",
}

local function apply_transparency()
	for _, group in ipairs(transparent_groups) do
		vim.api.nvim_set_hl(0, group, { bg = "none" })
	end
end

return {
	{
		"LazyVim/LazyVim",
		opts = {
			colorscheme = "tokyonight",
		},
	},

	{
		"folke/tokyonight.nvim",
		lazy = false,
		priority = 1000,
		init = function()
			local group = vim.api.nvim_create_augroup("TransparentBackground", {
				clear = true,
			})

			vim.api.nvim_create_autocmd("ColorScheme", {
				group = group,
				callback = apply_transparency,
			})

			if vim.g.colors_name then
				apply_transparency()
			end
		end,
		opts = {
			style = "night",
			transparent = false,
		},
	},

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

	{
		"folke/noice.nvim",
		opts = {
			presets = {
				command_palette = true,
				long_message_to_split = true,
				lsp_doc_border = true,
			},
		},
	},

	{
		"lukas-reineke/indent-blankline.nvim",
		main = "ibl",
		opts = {
			indent = {
				char = "│",
			},
			scope = {
				enabled = true,
			},
		},
	},

	{
		"HiPhish/rainbow-delimiters.nvim",
	},

	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = { "markdown" },
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
		},
		opts = {
			win_options = {
				conceallevel = {
					default = 0,
					rendered = 2,
				},
				concealcursor = {
					default = "",
					rendered = "nc",
				},
			},
		},
	},

	{
		"folke/which-key.nvim",
		event = "VeryLazy",
		opts = {
			preset = "modern",
			delay = 300,
		},
	},
}
