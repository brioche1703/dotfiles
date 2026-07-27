return {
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
}
