vim.keymap.set("n", "<leader>um", "<Cmd>RenderMarkdown buf_toggle<CR>", { desc = "Toggle Markdown rendering" })

local function jump_word(direction)
	if Snacks.words.is_enabled() then
		Snacks.words.jump(direction * vim.v.count1)
	elseif vim.w.word_pattern then
		for _ = 1, vim.v.count1 do
			if vim.fn.search(vim.w.word_pattern, direction == 1 and "W" or "bW") == 0 then
				break
			end
		end
	end
end

vim.keymap.set("n", "]]", function()
	jump_word(1)
end, { desc = "Next word occurrence" })

vim.keymap.set("n", "[[", function()
	jump_word(-1)
end, { desc = "Previous word occurrence" })

vim.keymap.set({ "n", "x", "o" }, ";j", function()
	require("flash").jump()
end, { desc = "Flash jump" })

local function picker(key, source, desc, opts)
	vim.keymap.set("n", key, function()
		Snacks.picker[source](opts)
	end, { desc = desc })
end

picker(";f", "files", "Find files", { hidden = true })
picker(";r", "grep", "Live grep", { hidden = true })
picker(";;", "resume", "Resume last picker")
picker([[\\]], "buffers", "Find open buffers", { confirm = { action = "jump", cmd = "drop" } })
picker(";e", "diagnostics", "Find diagnostics")
picker(";n", "notifications", "Show notification history")
picker(";h", "git_diff", "Find Git hunks", { group = false })

vim.keymap.set("n", "sf", function()
	require("oil").open_float(nil, { preview = {} })
end, { desc = "Open file explorer with preview" })

vim.api.nvim_create_autocmd("FileType", {
	pattern = "oil",
	group = vim.api.nvim_create_augroup("Brioche1703Oil", { clear = true }),
	callback = function(event)
		local oil = require("oil")
		vim.keymap.set("n", "h", function()
			oil.open()
		end, { buffer = event.buf, desc = "Open parent directory" })
		vim.keymap.set("n", "q", oil.close, { buffer = event.buf, desc = "Close file explorer" })
	end,
})

picker("gd", "lsp_definitions", "Go to definition")
picker("gD", "lsp_declarations", "Go to declaration")
picker("gy", "lsp_type_definitions", "Go to type definition")
picker("gr", "lsp_references", "List references")
picker(";c", "lsp_incoming_calls", "List incoming calls")

local function source_or_implementation()
	local ft = vim.bo.filetype
	if ft ~= "typescript" and ft ~= "typescriptreact" then
		Snacks.picker.lsp_implementations()
		return
	end

	local client = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })[1]
	if not client then
		vim.notify("No vtsls client attached", vim.log.levels.WARN)
		return
	end

	local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
	client:exec_cmd({
		command = "typescript.goToSourceDefinition",
		arguments = { params.textDocument.uri, params.position },
	}, { bufnr = vim.api.nvim_get_current_buf() }, function(err, locations)
		if err then
			vim.notify(err.message, vim.log.levels.ERROR)
		elseif not locations or #locations == 0 then
			vim.notify("No source definition found")
		elseif #locations == 1 then
			vim.lsp.util.show_document(locations[1], client.offset_encoding, { focus = true })
		else
			local items = vim.lsp.util.locations_to_items(locations, client.offset_encoding)
			vim.fn.setqflist({}, " ", { title = "Source definitions", items = items })
			Snacks.picker.qflist()
		end
	end)
end

local map = vim.keymap.set
local test = require("neotest")
map("n", "<leader>tt", test.run.run, { desc = "Run nearest test" })
map("n", "<leader>tf", function()
	test.run.run(vim.fn.expand("%:p"))
end, { desc = "Run tests in current file" })
map("n", "<leader>ta", function()
	test.run.run({ suite = true })
end, { desc = "Run all tests" })
map("n", "<leader>tl", test.run.run_last, { desc = "Repeat last test" })
map("n", "<leader>td", function()
	test.run.run({ strategy = "dap" })
end, { desc = "Debug nearest test" })
map("n", "<leader>ts", test.summary.toggle, { desc = "Toggle test summary" })
map("n", "<leader>to", function()
	test.output.open({ enter = true })
end, { desc = "Show test output" })
map("n", "<leader>tc", "<Cmd>CMakeRunTest<CR>", { desc = "Run CTest" })

map("n", "sz", function()
	Snacks.zen.zoom()
end, { desc = "Toggle window zoom" })

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("BriocheCppTextobjects", { clear = true }),
	pattern = { "cpp", "cpp.doxygen" },
	callback = function(event)
		local select_object = require("nvim-treesitter-textobjects.select").select_textobject
		local move = require("nvim-treesitter-textobjects.move")
		local function bind(modes, key, action, capture, desc)
			map(modes, key, function()
				action(capture, "textobjects")
			end, { buffer = event.buf, desc = desc })
		end

		for key, kind in pairs({ f = "function", c = "class", a = "parameter" }) do
			local label = kind == "parameter" and "argument" or kind
			local outer = "@" .. kind .. ".outer"
			bind({ "x", "o" }, "a" .. key, select_object, outer, "Around " .. label)
			bind({ "x", "o" }, "i" .. key, select_object, "@" .. kind .. ".inner", "Inside " .. label)
		end
		for key, kind in pairs({ f = "function", C = "class" }) do
			local outer = "@" .. kind .. ".outer"
			bind({ "n", "x", "o" }, "]" .. key, move.goto_next_start, outer, "Next " .. kind)
			bind({ "n", "x", "o" }, "[" .. key, move.goto_previous_start, outer, "Previous " .. kind)
		end
	end,
})

local dap = require("dap")
local dapui = require("dapui")

map("n", "<F5>", dap.continue, { desc = "Start or continue debugging" })
map("n", "<F9>", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
map("n", "<F6>", dap.step_over, { desc = "Step over" })
map("n", "<F7>", dap.step_into, { desc = "Step into" })
map("n", "<S-F7>", dap.step_out, { desc = "Step out" })
map("n", "<S-F5>", dap.terminate, { desc = "Stop debugging" })
-- Some terminals report Shift+F5 and Shift+F7 as higher function keys.
map("n", "<F17>", dap.terminate, { desc = "Stop debugging" })
map("n", "<F19>", dap.step_out, { desc = "Step out" })
map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
map("n", "<leader>dB", function()
	vim.ui.input({ prompt = "Breakpoint condition: " }, function(condition)
		if condition and condition ~= "" then
			dap.set_breakpoint(condition)
		end
	end)
end, { desc = "Set conditional breakpoint" })
map("n", "<leader>du", dapui.toggle, { desc = "Toggle debug UI" })
map({ "n", "x" }, "<leader>de", dapui.eval, { desc = "Evaluate expression" })
map("n", "<leader>dr", dap.repl.toggle, { desc = "Toggle debug REPL" })
map("n", "<leader>dl", dap.run_last, { desc = "Run last debug configuration" })
map("n", "<leader>dp", dap.pause, { desc = "Pause execution" })
map("n", "<leader>dx", dap.clear_breakpoints, { desc = "Clear all breakpoints" })
map("n", "gI", source_or_implementation, { desc = "Go to source definition or implementation" })
map("n", "K", vim.lsp.buf.hover, { desc = "Show hover documentation" })
map("n", "gK", vim.lsp.buf.signature_help, { desc = "Show signature help" })
map("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Show signature help" })
map("n", "<C-j>", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic with details" })
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Show code actions" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>cR", function()
	Snacks.rename.rename_file()
end, { desc = "Rename file and update imports" })
map("n", "<leader>f", function()
	require("conform").format({ timeout_ms = 1000, lsp_format = "fallback" })
end, { desc = "Format buffer" })
map("n", "<leader>cl", "<Cmd>checkhealth vim.lsp<CR>", { desc = "Show LSP information" })

local signs = require("gitsigns")
map("n", "<leader>gb", signs.blame_line, { desc = "Blame line" })
map("n", "<leader>gB", signs.blame, { desc = "Blame buffer" })
map("n", "<leader>go", function()
	local file = vim.api.nvim_buf_get_name(0)
	if not vim.b.gitsigns_status_dict or file == "" then
		return vim.notify("No tracked file to blame", vim.log.levels.WARN)
	end
	local line = tostring(vim.fn.line("."))
	local result = vim.system({
		"git",
		"-c",
		"core.quotePath=false",
		"blame",
		"--line-porcelain",
		"-L",
		line .. "," .. line,
		"--contents",
		"-",
		"--",
		vim.fs.basename(file),
	}, { cwd = vim.fs.dirname(file), stdin = vim.api.nvim_buf_get_lines(0, 0, -1, false), text = true }):wait()
	local sha = result.stdout:match("^(%x+)")
	local path = result.stdout:match("\nfilename ([^\n]+)")
	if not sha or not path or sha:match("^0+$") then
		return vim.notify(result.code == 0 and "Line has no commit yet" or result.stderr, vim.log.levels.WARN)
	end
	signs.show(sha .. ":" .. path, { open = "tabnew" })
end, { desc = "Open file at line's last commit" })
map("n", "<leader>gs", function()
	local hunks = signs.get_hunks()
	if hunks and #hunks == 0 then
		signs.reset_buffer_index()
	elseif hunks then
		signs.stage_buffer()
	end
end, { desc = "Stage or unstage buffer" })
map("n", "<leader>gh", signs.stage_hunk, { desc = "Stage or unstage hunk" })
map("n", "<leader>gd", MiniDiff.toggle_overlay, { desc = "Toggle diff overlay" })
map("n", "]c", function()
	MiniDiff.goto_hunk("next", { n_times = vim.v.count1 })
end, { desc = "Next hunk" })
map("n", "[c", function()
	MiniDiff.goto_hunk("prev", { n_times = vim.v.count1 })
end, { desc = "Previous hunk" })

map("n", "<leader>dv", function()
	if require("codediff").get_session(vim.api.nvim_get_current_tabpage()) then
		vim.cmd.tabclose()
	else
		vim.cmd.CodeDiff()
	end
end, { desc = "Toggle diff view" })
map("n", "<leader>dh", "<Cmd>CodeDiff history %<CR>", { desc = "File history" })
map("n", "<leader>dH", "<Cmd>CodeDiff history<CR>", { desc = "Repository history" })

map("n", ";g", require("brioche1703.plugins.git").lazygit, { desc = "Open Lazygit" })

require("brioche1703.plugins.ai")({
	accept = "<C-l>",
	accept_word = "<M-l>",
	accept_line = "<M-L>",
	next = "<M-]>",
	prev = "<M-[>",
	dismiss = "<C-]>",
})
