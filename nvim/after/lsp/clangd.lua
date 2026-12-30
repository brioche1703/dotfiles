local function database_dir(root)
	if not root or vim.uv.fs_stat(root .. "/compile_flags.txt") then
		return
	end

	-- Keep explicit database choices in .clangd ahead of build directory discovery.
	local config = root .. "/.clangd"
	if
		vim.fn.filereadable(config) == 1 and table.concat(vim.fn.readfile(config), "\n"):find("CompilationDatabase%s*:")
	then
		return
	end

	local project = require("cmake-tools").get_config()
	if vim.fs.normalize(project.cwd) == vim.fs.normalize(root) then
		local active = project:build_directory_path()
		if vim.uv.fs_stat(active .. "/compile_commands.json") then
			return active
		end
	end

	for _, pattern in ipairs({ "", "build/", "build/*/", "out/build/*/", "cmake-build-*/" }) do
		local matches = vim.fn.globpath(root, pattern .. "compile_commands.json", false, true)
		if #matches > 0 then
			return vim.fs.dirname(matches[1])
		end
	end
end

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("ClangdAttach", { clear = true }),
	callback = function(event)
		local client = vim.lsp.get_client_by_id(event.data.client_id)
		if not client or client.name ~= "clangd" then
			return
		end

		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = event.buf, desc = desc })
		end

		map("gh", "<Cmd>ClangdSwitchSourceHeader<CR>", "Switch between header and source")
		map("<leader>ct", "<Cmd>ClangdTypeHierarchy<CR>", "Show type hierarchy")
		map("<leader>cs", "<Cmd>ClangdSymbolInfo<CR>", "Show symbol information")
		map("<leader>cA", "<Cmd>ClangdAST<CR>", "Show abstract syntax tree")
		map("<leader>cm", function()
			vim.lsp.buf.code_action({
				filter = function(action)
					return action.title:match("^Expand macro") ~= nil
				end,
				apply = true,
			})
		end, "Expand macro under cursor")

		if client:supports_method("textDocument/inlayHint") then
			local filter = { bufnr = event.buf }
			vim.lsp.inlay_hint.enable(true, filter)
			map("<leader>ci", function()
				vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
			end, "Toggle inlay hints")
		end
	end,
})

return {
	filetypes = { "cpp", "cpp.doxygen" },
	root_dir = function(bufnr, on_dir)
		-- Debug symbols can point to source directories on the compiler's build machine.
		local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr))
		if not dir or vim.fn.isdirectory(dir) == 0 then
			return
		end
		local root = vim.fs.root(bufnr, { "compile_commands.json", "compile_flags.txt", ".clangd" })
		on_dir(root or vim.fs.root(bufnr, { "CMakeLists.txt", ".git" }) or dir)
	end,
	cmd = function(dispatchers, config)
		local cmd = {
			"clangd",
			"--background-index",
			"--clang-tidy",
			"--completion-style=detailed",
			"--header-insertion=iwyu",
			"--enable-config",
		}
		local dir = database_dir(config.root_dir)
		if dir then
			table.insert(cmd, "--compile-commands-dir=" .. dir)
		end
		return vim.lsp.rpc.start(cmd, dispatchers)
	end,
	init_options = { fallbackFlags = { "-std=c++20" } },
}
