local treesitter = require("nvim-treesitter")

treesitter.install({
	"astro",
	"bash",
	"c",
	"cmake",
	"cpp",
	"css",
	"diff",
	"fish",
	"gitignore",
	"go",
	"graphql",
	"html",
	"http",
	"java",
	"javascript",
	"jsdoc",
	"json",
	"lua",
	"luadoc",
	"luap",
	"markdown",
	"markdown_inline",
	"php",
	"printf",
	"python",
	"query",
	"regex",
	"rust",
	"scss",
	"sql",
	"svelte",
	"toml",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"xml",
	"yaml",
})

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("Brioche1703Treesitter", { clear = true }),
	callback = function(event)
		if pcall(vim.treesitter.start, event.buf) then
			vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end,
})

require("nvim-treesitter-textobjects").setup({
	select = { lookahead = true },
})

require("treesitter-context").setup({
	max_lines = 3,
	on_attach = function(buf)
		local ft = vim.bo[buf].filetype
		return ft == "cpp" or ft == "cpp.doxygen"
	end,
})

require("render-markdown").setup({
	indent = { enabled = true, per_level = 2, skip_level = 1 },
	code = { enabled = true, style = "full", highlight_inline = "RenderMarkdownCodeInline" },
	pipe_table = { enabled = true, style = "full" },
	bullet = { enabled = true },
	checkbox = { enabled = true },
})

require("todo-comments").setup()

vim.lsp.document_color.enable(false)
require("nvim-highlight-colors").setup({
	render = "background",
	enable_hex = true,
	enable_rgb = true,
	enable_hsl = true,
	enable_ansi = true,
	enable_var_usage = true,
	enable_named_colors = false,
	enable_tailwind = false,
})
