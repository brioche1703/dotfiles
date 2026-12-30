return function(keymap)
	local server = vim.fn.stdpath("data")
		.. "/mason/packages/copilot-language-server/node_modules/@github/copilot-language-server/dist/language-server.js"
	require("copilot").setup({
		server = { type = "nodejs", custom_server_filepath = vim.fn.filereadable(server) == 1 and server or nil },
		suggestion = { enabled = true, auto_trigger = true, keymap = keymap },
		filetypes = { markdown = true, help = true },
	})
end
