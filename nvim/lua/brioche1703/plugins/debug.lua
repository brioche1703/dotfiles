local dap = require("dap")
local ui = require("dapui")
local cmake = require("cmake-tools")
local icons = require("mini.icons")

ui.setup()
require("nvim-dap-virtual-text").setup()

for sign, kind in pairs({
	Breakpoint = "breakpoint",
	BreakpointCondition = "conditionalbreakpoint",
	BreakpointRejected = "rejectedbreakpoint",
	LogPoint = "info",
}) do
	local glyph, hl = icons.get("lsp", kind)
	vim.fn.sign_define("Dap" .. sign, { text = glyph, texthl = hl, numhl = hl })
end

-- Use native signs in C++ windows so a breakpoint can share a line with another sign.
vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter" }, {
	group = vim.api.nvim_create_augroup("BriocheCppGutter", { clear = true }),
	callback = function(event)
		local ft = vim.bo[event.buf].filetype
		if ft == "cpp" or ft == "cpp.doxygen" then
			for _, win in ipairs(vim.fn.win_findbuf(event.buf)) do
				vim.wo[win][0].statuscolumn = ""
				vim.wo[win][0].signcolumn = "yes:2"
			end
		end
	end,
})

dap.listeners.after.event_initialized.brioche = function(session)
	session.on_close.brioche = vim.schedule_wrap(function()
		if not dap.session() then
			ui.close()
		end
	end)
	ui.open()
end

local adapter = { type = "executable", command = "lldb-dap" }
-- LLVM 22 on Windows links against python311.dll. Keep uv's runtime local to LLDB.
if vim.fn.has("win32") == 1 then
	local python = vim.fs.joinpath(vim.env.APPDATA, "uv", "python", "cpython-3.11-windows-x86_64-none")
	if vim.uv.fs_stat(vim.fs.joinpath(python, "python311.dll")) then
		local env = {}
		for key, value in pairs(vim.fn.environ()) do
			if key:upper() == "PATH" then
				value = value .. ";" .. python
			end
			table.insert(env, key .. "=" .. value)
		end
		adapter.options = { env = env }
	end
end
dap.adapters["lldb-dap"] = adapter
dap.adapters.lldb = adapter

-- Windows reports exit 1 when nvim-dap sends SIGINT after a terminated event.
local expected, deadline
dap.listeners.before.event_terminated.brioche = function(session)
	local kind = session.config.type
	if vim.fn.has("win32") == 1 and (kind == "lldb-dap" or kind == "lldb") then
		expected = ("command `lldb-dap` of adapter `%s` exited with 1."):format(kind)
		deadline = vim.uv.now() + 1000
	end
end
dap.listeners.on_config.brioche = function(config)
	expected = nil
	return config
end

local function show_notification(notif)
	if expected and notif.title == "DAP" and vim.startswith(notif.msg, expected) then
		expected = nil
		return vim.uv.now() > deadline
	end
	return true
end

local function program(path, shortcut)
	return function()
		if path and vim.fn.filereadable(path) == 1 then
			return path
		end
		vim.notify("Build the executable first with " .. shortcut, vim.log.levels.WARN)
		return dap.ABORT
	end
end

-- Keep nvim-dap's built-in .vscode/launch.json provider alongside these configurations.
dap.providers.configs.brioche = function(buf)
	local ft = vim.bo[buf].filetype
	if ft ~= "cpp" and ft ~= "cpp.doxygen" then
		return {}
	end
	local configs = {}
	local source = vim.api.nvim_buf_get_name(buf)
	if source ~= "" then
		table.insert(configs, {
			name = "Standalone: " .. vim.fs.basename(source),
			type = "lldb-dap",
			request = "launch",
			program = program(require("brioche1703.cpp_run").executable(source), "<leader>rb"),
			cwd = vim.fs.dirname(source),
		})
	end
	local target = cmake.is_cmake_project() and cmake.get_launch_target()
	if target then
		local path = cmake.get_launch_target_path()
		table.insert(configs, {
			name = "CMake: " .. target,
			type = "lldb-dap",
			request = "launch",
			program = program(path, "<leader>mb"),
			cwd = path and cmake.get_launch_path(target) or vim.fn.getcwd(),
			args = cmake.get_launch_args(),
		})
	end
	return configs
end

return { show_notification = show_notification }
