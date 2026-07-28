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

local lazyvim_config_path = vim.fn.stdpath("config") .. "/lazyvim.json"
local lazyvim_config = vim.json.decode(table.concat(vim.fn.readfile(lazyvim_config_path), "\n"))

local spec = {
	-- LazyVim must be loaded first
	{ "LazyVim/LazyVim", import = "lazyvim.plugins" },
}

for _, extra in ipairs(lazyvim_config.extras or {}) do
	table.insert(spec, { import = extra })
end

-- Your own plugin files must be loaded last
table.insert(spec, { import = "plugins" })

require("lazy").setup({
	spec = spec,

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
