return {
	{
		keymap = {
			preset = "none",

			-- Show completion
			["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },

			-- Navigate
			["<C-j>"] = { "select_next", "fallback" },
			["<C-k>"] = { "select_prev", "fallback" },

			-- Accept
			["<CR>"] = { "accept", "fallback" },

			-- Close
			["<C-e>"] = { "hide", "fallback" },

			-- Snippets
			["<Tab>"] = { "snippet_forward", "fallback" },
			["<S-Tab>"] = { "snippet_backward", "fallback" },
		},

		"saghen/blink.cmp",
		version = "*",

		dependencies = {
			"rafamadriz/friendly-snippets",
		},

		opts = {
			keymap = {
				preset = "default",
			},

			appearance = {
				nerd_font_variant = "mono",
			},

			completion = {
				documentation = {
					auto_show = true,
					auto_show_delay_ms = 250,
				},
			},

			sources = {
				default = {
					"lsp",
					"path",
					"snippets",
					"buffer",
				},
			},

			fuzzy = {
				implementation = "prefer_rust_with_warning",
			},
		},
	},
}
