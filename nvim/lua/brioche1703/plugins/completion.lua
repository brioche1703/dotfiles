require("mini.pairs").setup({
	modes = { insert = true, command = true },
})

local kind_icons = {}
for _, kind in ipairs(vim.lsp.protocol.CompletionItemKind) do
	kind_icons[kind] = MiniIcons.get("lsp", kind:lower())
end

require("blink.cmp").setup({
	keymap = { preset = "enter" },
	appearance = { kind_icons = kind_icons },
	completion = {
		accept = { auto_brackets = { enabled = true } },
		documentation = { auto_show = true, auto_show_delay_ms = 200 },
		menu = { draw = { treesitter = { "lsp" } } },
		ghost_text = { enabled = false },
	},
	cmdline = {
		completion = {
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
			list = { selection = { preselect = false } },
		},
	},
})
