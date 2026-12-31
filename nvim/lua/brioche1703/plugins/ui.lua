local icons = require("mini.icons")
icons.setup({
	lsp = {
		breakpoint = { glyph = "●", hl = "DiagnosticError" },
		conditionalbreakpoint = { glyph = "◆", hl = "DiagnosticWarn" },
		rejectedbreakpoint = { glyph = "○", hl = "DiagnosticHint" },
		error = { glyph = "", hl = "DiagnosticError" },
		warn = { glyph = "", hl = "DiagnosticWarn" },
		info = { glyph = "", hl = "DiagnosticInfo" },
		hint = { glyph = "󰌵", hl = "DiagnosticHint" },
	},
})
icons.mock_nvim_web_devicons()

require("solarized-osaka").setup({
	style = "vivid",
	transparent = true,
})
vim.cmd.colorscheme("solarized-osaka")

require("which-key").setup({
	-- Let Space c and Space d resolve as operators before showing their groups.
	delay = vim.o.timeoutlen + 25,
	spec = {
		{ "<leader>b", group = "Buffers" },
		{ "<leader>c", group = "Code" },
		{ "<leader>d", group = "Debug / Diff" },
		{ "<leader>g", group = "Git" },
		{ "<leader>t", group = "Test" },
		{ "<leader>u", group = "UI" },
		{ "<leader>y", group = "Copy" },
	},
})

-- Recover a missing leader trigger without intercepting which-key's replay of shortcuts.
vim.api.nvim_create_autocmd("CursorHold", {
	group = vim.api.nvim_create_augroup("BriocheWhichKey", { clear = true }),
	callback = function(event)
		if vim.fn.mode() ~= "n" or vim.fn.reg_recording() ~= "" or vim.fn.reg_executing() ~= "" then
			return
		end
		if vim.fn.maparg("<leader>", "n") ~= "" then
			return
		end
		local buffers = require("which-key.buf")
		local opts = { buf = event.buf, mode = "n" }
		buffers.clear(opts)
		buffers.get(opts)
	end,
})

require("tiny-cmdline").setup({
	position = { x = "50%", y = "20%" },
	native_dialogs = true,
	on_reposition = require("tiny-cmdline").adapters.blink,
})

Brioche1703.tabline.setup()

local lualine = require("lualine")
local markers = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

local function project_root()
	if vim.bo.buftype ~= "" or vim.api.nvim_buf_get_name(0) == "" then
		return nil
	end
	return vim.fs.root(0, markers)
end

local function root_name()
	local root = project_root()
	if root and root ~= vim.fs.normalize(vim.fn.getcwd()) then
		return vim.fs.basename(root)
	end
	return ""
end

local function pretty_path()
	local name = vim.api.nvim_buf_get_name(0)
	if name == "" then
		return "[No Name]"
	end
	local root = project_root()
	local path = root and vim.fs.relpath(root, name) or vim.fn.fnamemodify(name, ":~:.")
	if vim.fn.strdisplaywidth(path) > vim.o.columns * 0.4 then
		path = vim.fn.pathshorten(path)
	end
	return path:gsub("%%", "%%%%") .. (vim.bo.modified and " [+]" or "")
end

local function recording()
	local register = vim.fn.reg_recording()
	return register ~= "" and "REC @" .. register or ""
end

local events = vim.deepcopy(lualine.get_config().options.refresh.events)
vim.list_extend(events, { "RecordingEnter", "RecordingLeave" })

lualine.setup({
	options = {
		theme = "auto",
		globalstatus = true,
		refresh = { events = events },
	},
	sections = {
		lualine_a = { "mode" },
		lualine_b = { "branch" },
		lualine_c = { root_name, { "filetype", icon_only = true }, pretty_path },
		lualine_x = { recording, "diagnostics", "diff" },
		lualine_y = { "progress" },
		lualine_z = { "location" },
	},
})

require("incline").setup({
	window = { placement = { vertical = "top", horizontal = "right" } },
	hide = { cursorline = true },
	render = function(props)
		local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
		if name == "" then
			name = "[No Name]"
		end
		local icon, highlight = icons.get("file", name)
		return { { icon, group = highlight }, " ", name, vim.bo[props.buf].modified and " [+]" or "" }
	end,
})

require("snacks").setup({
	notifier = {
		enabled = true,
		filter = function(notif)
			local debug_config = package.loaded["brioche1703.plugins.debug"]
			return not debug_config or debug_config.show_notification(notif)
		end,
	},
	picker = { enabled = true },
	indent = { enabled = true },
	statuscolumn = { enabled = true },
	words = { enabled = true },
	scroll = { enabled = false },
})

-- Use literal whole words when no language server provides references.
vim.api.nvim_create_autocmd({ "CursorMoved", "BufWinEnter", "WinEnter", "InsertLeave", "LspAttach" }, {
	group = vim.api.nvim_create_augroup("Brioche1703Words", { clear = true }),
	callback = function()
		local pattern
		if vim.bo.buftype == "" and not Snacks.words.is_enabled() then
			local word = vim.fn.expand("<cword>")
			local char = vim.fn.strcharpart(vim.fn.getline("."):sub(vim.fn.col(".")), 0, 1)
			if vim.fn.match(char, [[\k]]) >= 0 then
				pattern = [[\C\V\<]] .. vim.fn.escape(word, [[\]]) .. [[\>]]
			end
		end
		if vim.w.word_pattern == pattern then
			return
		end
		if vim.w.word_match then
			vim.fn.matchdelete(vim.w.word_match)
			vim.w.word_match = nil
		end
		vim.w.word_pattern = pattern
		if pattern then
			vim.w.word_match = vim.fn.matchadd("LspReferenceText", pattern, -1)
		end
	end,
})
