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
			colorscheme = "tokyonight-moon",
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
							icon = "󱞁 ",
							key = "n",
							desc = "Notes",
							action = function()
								require("config.notes").home()
							end,
						},
						{
							icon = "󰧮 ",
							key = "m",
							desc = "New meeting",
							action = function()
								require("config.notes").meeting()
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
							key = "N",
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
				force = false,
				resolve = function(file, src)
					if src:match("^%a:[/\\]") or src:match("^/") or src:match("^https?://") or src:match("^data:") then
						return src
					end

					local dir = vim.fs.dirname(file)
					local candidates = {
						dir .. "/" .. src,
						dir .. "/attachments/" .. src,
						vim.fn.expand("~/Dev/Notes/attachments/") .. src,
					}

					for _, candidate in ipairs(candidates) do
						if vim.fn.filereadable(candidate) == 1 then
							return candidate
						end
					end
				end,
				doc = {
					enabled = true,
					inline = false,
					float = true,
				},
				convert = {
					notify = true,
				},
			},
			zen = {
				toggles = {
					dim = true,
					git_signs = false,
					diagnostics = false,
				},
				win = {
					width = 100,
				},
			},
		},
		keys = {
			{
				"<leader>z",
				function()
					Snacks.zen()
				end,
				desc = "Toggle Zen Mode",
			},
			{
				"<leader>Z",
				function()
					Snacks.zen.zoom()
				end,
				desc = "Toggle Zoom",
			},
			{
				"<leader>ih",
				function()
					Snacks.image.hover()
				end,
				desc = "Hover image",
			},
			{
				"<leader>D",
				function()
					Snacks.dashboard.open()
				end,
				desc = "Dashboard",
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
			heading = {
				icons = {
					"󰲡 ",
					"󰲣 ",
					"󰲥 ",
					"󰲧 ",
					"󰲩 ",
					"󰲫 ",
				},
				sign = false,
				width = "block",
				left_pad = 0,
				right_pad = 1,
			},
			bullet = {
				icons = {
					"•",
					"◦",
					"▪",
				},
			},
			checkbox = {
				enabled = true,
				unchecked = {
					icon = "󰄱 ",
					highlight = "RenderMarkdownUnchecked",
				},
				checked = {
					icon = "󰱒 ",
					highlight = "RenderMarkdownChecked",
				},
			},
			code = {
				sign = false,
				width = "block",
				right_pad = 1,
				border = "thin",
			},
			quote = {
				icon = "▌",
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
