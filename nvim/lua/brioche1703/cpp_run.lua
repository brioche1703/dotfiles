local M = {}
local api = vim.api
local building, job, terminal

function M.executable(source)
	return vim.fs.joinpath(vim.fn.stdpath("cache"), "cpp", vim.fn.sha256(source), "program.exe")
end

local function stop()
	if job then
		vim.fn.jobstop(job)
	end
end

local function run(exe, args, cwd)
	local win = terminal and vim.fn.bufwinid(terminal) or -1
	if win == -1 then
		vim.cmd("botright 12new")
	else
		api.nvim_set_current_win(win)
		vim.cmd.enew()
	end
	terminal = api.nvim_get_current_buf()
	vim.bo.bufhidden = "wipe"
	vim.keymap.set("n", "<leader>rs", stop, { buffer = terminal, desc = "Stop program" })
	vim.keymap.set("t", "kj", [[<C-\><C-n>]], { buffer = terminal, desc = "Exit terminal mode" })
	local id = vim.fn.jobstart(vim.list_extend({ exe }, args), {
		term = true,
		cwd = cwd,
		on_exit = function(channel)
			if job == channel then
				job = nil
			end
		end,
	})
	if id <= 0 then
		return vim.notify("Could not start " .. exe, vim.log.levels.ERROR)
	end
	job = id
	vim.cmd.startinsert()
end

-- nil builds only. An empty argument list runs without arguments.
local function build(buf, args)
	if building or job then
		return vim.notify("A standalone build or program is already active", vim.log.levels.WARN)
	end
	local source = api.nvim_buf_get_name(buf)
	if source == "" or vim.bo[buf].buftype ~= "" then
		return vim.notify("Save the C++ file first", vim.log.levels.WARN)
	end
	api.nvim_buf_call(buf, function()
		vim.cmd.update()
	end)
	if vim.bo[buf].modified then
		return vim.notify("File was not saved", vim.log.levels.ERROR)
	end

	local exe = M.executable(source)
	local dir = vim.fs.dirname(exe)
	vim.fn.mkdir(dir, "p")
	local cmd = {
		"clang++",
		"-std=c++20",
		"-g",
		"-Wall",
		"-Wextra",
		"-Wpedantic",
		"-fno-color-diagnostics",
		"-fdiagnostics-format=clang",
		source,
		"-o",
		exe,
	}
	local ok, process = pcall(
		vim.system,
		cmd,
		{ cwd = dir, text = true },
		vim.schedule_wrap(function(result)
			building = nil
			local output = (result.stderr or "") .. (result.stdout or "")
			local failed = result.code ~= 0 or result.signal ~= 0
			if failed and output == "" then
				output = "clang++ exited with code " .. result.code
			end
			vim.fn.setqflist({}, " ", {
				title = "clang++ " .. vim.fs.basename(source),
				lines = vim.split(output, "\n", { trimempty = true }),
				efm = "%f:%l:%c: %trror: %m,%f:%l:%c: %tarning: %m,%f:%l:%c: %tote: %m,%f:%l:%c: %m,%+G%.%#",
			})
			if failed then
				vim.cmd.copen()
			elseif args then
				run(exe, args, vim.fs.dirname(source))
			else
				vim.notify("Built " .. exe)
			end
		end)
	)
	if ok then
		building = process
	else
		vim.notify(tostring(process), vim.log.levels.ERROR)
	end
end

-- Keep quoted spaces and Windows path separators without invoking a shell.
local function with_args(buf)
	vim.ui.input({ prompt = "Program arguments: " }, function(input)
		if not input then
			return
		end
		local args, word, quote = {}, "", nil
		local started = false
		for char in (input .. " "):gmatch(".") do
			if char == quote then
				quote = nil
			elseif not quote and (char == '"' or char == "'") then
				quote, started = char, true
			elseif not quote and char:match("%s") then
				if started then
					table.insert(args, word)
					word, started = "", false
				end
			else
				word, started = word .. char, true
			end
		end
		if quote then
			return vim.notify("Unclosed quote in arguments", vim.log.levels.WARN)
		end
		build(buf, args)
	end)
end

function M.attach(buf)
	require("which-key").add({ { "<leader>r", group = "Run", buffer = buf } })
	local function map(key, action, desc)
		vim.keymap.set("n", "<leader>r" .. key, action, { buffer = buf, desc = desc })
	end
	map("r", function()
		build(buf, {})
	end, "Compile and run current file")
	map("b", function()
		build(buf)
	end, "Compile current file")
	map("a", function()
		with_args(buf)
	end, "Compile and run with arguments")
	map("s", stop, "Stop program")
end

return M
