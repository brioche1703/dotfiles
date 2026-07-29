local opt = vim.opt

if vim.fn.has("win32") == 1 and vim.env.WEZTERM_PANE then
	-- Snacks can miss WezTerm's terminal response on Windows, so keep the
	-- terminal backend explicit without forcing the SSH/remote transfer path.
	vim.env.SNACKS_WEZTERM = "true"
	vim.env.SNACKS_SSH = nil
end

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Indentation
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4

opt.autoindent = true
opt.smartindent = false
opt.cindent = true
opt.breakindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- Interface
opt.termguicolors = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.scrolloff = 8
opt.sidescrolloff = 8

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Files
opt.swapfile = false
opt.backup = false
opt.undofile = true

-- Completion
opt.completeopt = {
	"menu",
	"menuone",
	"noselect",
}

-- Mouse and clipboard
opt.mouse = "a"
opt.clipboard = "unnamedplus"

-- Faster updates
opt.updatetime = 250
opt.timeoutlen = 300

vim.diagnostic.config({
	virtual_text = true,
	signs = true,
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = {
		border = "rounded",
		source = true,
	},
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "markdown",
	callback = function()
		vim.opt_local.conceallevel = 2
		vim.opt_local.concealcursor = "nc"
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.breakindent = true
		vim.opt_local.spell = true
		vim.opt_local.colorcolumn = ""
		vim.opt_local.number = true
		vim.opt_local.relativenumber = false
		vim.opt_local.cursorline = false
	end,
})

vim.opt.winborder = "rounded"
