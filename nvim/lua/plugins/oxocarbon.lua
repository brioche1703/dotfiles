return {
	{
		"nyoom-engineering/oxocarbon.nvim",
		priority = 1000,
	},

	{
		"LazyVim/LazyVim",
		opts = {
			colorscheme = "oxocarbon",
		},
	},

	{
		"nvim-lua/plenary.nvim",
		init = function()
			local group = vim.api.nvim_create_augroup("TransparentBackground", {
				clear = true,
			})

			vim.api.nvim_create_autocmd("ColorScheme", {
				group = group,
				callback = function()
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

					for _, group_name in ipairs(transparent_groups) do
						vim.api.nvim_set_hl(0, group_name, { bg = "none" })
					end
				end,
			})
		end,
	},
}
