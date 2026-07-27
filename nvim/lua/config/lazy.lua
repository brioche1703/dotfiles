local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
	local result = vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})

	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ result, "WarningMsg" },
		}, true, {})

		return
	end
end

vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
	spec = {
		-- LazyVim must be loaded first
		{ "LazyVim/LazyVim", import = "lazyvim.plugins" },

		-- LazyVim extras go here, if you use any
		{ import = "lazyvim.plugins.extras.lang.python" },
		{ import = "lazyvim.plugins.extras.lang.clangd" },

		-- Your own plugin files must be loaded last
		{ import = "plugins" },
	},

	checker = {
		enabled = true,
		notify = false,
	},

	change_detection = {
		notify = false,
	},

	pkg = {
		sources = {
			"lazy",
			"packspec",
		},
	},

	rocks = {
		enabled = false,
	},
})
