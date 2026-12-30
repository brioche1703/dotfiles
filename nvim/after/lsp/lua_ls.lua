return {
	settings = {
		Lua = {
			runtime = { version = "LuaJIT" },
			workspace = { library = { vim.env.VIMRUNTIME } },
			hint = { enable = true, paramType = true },
			diagnostics = { disable = { "trailing-space", "lowercase-global" } },
		},
	},
}
