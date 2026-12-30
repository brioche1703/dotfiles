vim.filetype.add({ extension = { mdx = "mdx" } })

local web = { "oxfmt", "prettierd", "prettier", stop_after_first = true }

require("conform").setup({
	format_on_save = function(buf)
		if not vim.b[buf].disable_autoformat then
			return { timeout_ms = 1000, lsp_format = "fallback" }
		end
	end,
	formatters_by_ft = {
		c = { "clang-format" },
		cpp = { "clang-format" },
		objc = { "clang-format" },
		objcpp = { "clang-format" },
		javascript = web,
		typescript = web,
		javascriptreact = web,
		typescriptreact = web,
		json = web,
		css = web,
		scss = web,
		less = web,
		html = web,
		markdown = web,
		mdx = web,
		yaml = web,
		lua = { "stylua" },
		sh = { "shfmt" },
		fish = { "fish_indent" },
	},
	formatters = {
		["clang-format"] = { prepend_args = { "--style=file", "--fallback-style=Microsoft" } },
		oxfmt = {
			require_cwd = true,
			cwd = function(_, ctx)
				local root = vim.fs.root(
					ctx.dirname,
					{ ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts", "oxfmt.config.mts" }
				)
				if root then
					return root
				end
				-- Plain Vite projects may use Prettier.
				local vite =
					vim.fs.find({ "vite.config.ts", "vite.config.js" }, { path = ctx.dirname, upward = true })[1]
				if vite and table.concat(vim.fn.readfile(vite), "\n"):find("vite-plus", 1, true) then
					return vim.fs.dirname(vite)
				end
			end,
		},
	},
})
