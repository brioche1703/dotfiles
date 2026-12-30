local cmake = require("cmake-tools")
local executors = require("cmake-tools.executors")
local quickfix = executors.quickfix
local api = vim.api

-- Keep the plugin's job control and error parsing, and mirror output in a terminal.
local build = setmetatable({}, { __index = quickfix })
local buffer, channel
function build.show()
	if buffer and api.nvim_buf_is_valid(buffer) and vim.fn.bufwinid(buffer) == -1 then
		api.nvim_open_win(buffer, false, { split = "below", win = -1, height = 12 })
	end
end

function build.close()
	local win = buffer and vim.fn.bufwinid(buffer) or -1
	if win ~= -1 then
		api.nvim_win_close(win, false)
	end
end

local function refresh_clangd(cwd)
	for _, client in ipairs(vim.lsp.get_clients({ name = "clangd" })) do
		if client.root_dir and vim.fs.normalize(client.root_dir) == vim.fs.normalize(cwd) then
			local buf = next(client.attached_buffers)
			if buf then
				api.nvim_buf_call(buf, function()
					vim.cmd("lsp restart clangd")
				end)
			end
		end
	end
end

function build.run(cmd, script, env, args, cwd, opts, on_exit, on_output)
	local configure = vim.tbl_contains(args, "-B") or args[1] == "--preset"
	if configure then
		env = vim.tbl_extend("keep", env, { CMAKE_GENERATOR = vim.env.CMAKE_GENERATOR or "Ninja" })
	end

	if not buffer or not api.nvim_buf_is_valid(buffer) then
		buffer = api.nvim_create_buf(false, true)
		vim.bo[buffer].bufhidden = "hide"
		build.show()
		api.nvim_buf_set_name(buffer, "cmake://build")
		channel = api.nvim_open_term(buffer, {})
	else
		build.show()
	end
	local buf = buffer
	local output = channel
	local function write(line)
		if api.nvim_buf_is_valid(buf) then
			api.nvim_chan_send(output, line .. "\r\n")
		end
	end
	write("$ " .. cmd .. " " .. table.concat(args, " "))
	quickfix.run(cmd, script, env, args, cwd, opts, function(code)
		write("Exited with code " .. code)
		on_exit(code)
		if configure and code == 0 then
			refresh_clangd(cwd)
		end
	end, function(data, err)
		write(data or err or "")
		on_output(data, err)
	end)
end

executors.build_terminal = build
cmake.setup({
	cmake_use_preset = true,
	cmake_build_directory = "build/${variant:buildType}",
	cmake_generate_options = { "-DCMAKE_EXPORT_COMPILE_COMMANDS=ON" },
	-- clangd reads the active build directory directly, including preset paths.
	cmake_compile_commands_options = { action = "none" },
	cmake_executor = {
		name = "build_terminal",
		default_opts = {
			build_terminal = { show = "only_on_error", position = "belowright", size = 8, encoding = "utf-8" },
		},
	},
	cmake_runner = { name = "terminal" },
})

-- The plugin registers its exit hook only when started inside a CMake project.
if not cmake.is_cmake_project() then
	vim.api.nvim_create_autocmd("VimLeavePre", {
		callback = function()
			if cmake.is_cmake_project() then
				local config = cmake.get_config()
				require("cmake-tools.session").save(config.cwd, config)
			end
		end,
	})
end

require("which-key").add({ { "<leader>m", group = "CMake" } })
local function map(key, action, desc)
	vim.keymap.set("n", "<leader>m" .. key, action, { desc = desc })
end

map("g", "<Cmd>CMakeGenerate<CR>", "Configure project")
map("b", "<Cmd>CMakeBuild<CR>", "Build project")
map("r", "<Cmd>CMakeRun<CR>", "Build and run launch target")
map("c", "<Cmd>CMakeClean<CR>", "Clean build")
map("B", "<Cmd>CMakeBuild!<CR>", "Clean and rebuild")
map("t", "<Cmd>CMakeSelectBuildTarget<CR>", "Select build target")
map("l", "<Cmd>CMakeSelectLaunchTarget<CR>", "Select launch target")
map("v", "<Cmd>CMakeSelectBuildType<CR>", "Select build configuration")
map("p", "<Cmd>CMakeSelectConfigurePreset<CR>", "Select configure preset")
map("s", function()
	cmake.stop_executor()
	cmake.stop_runner()
end, "Stop CMake task")
map("q", function()
	cmake.close_runner()
	cmake.close_executor()
end, "Close CMake build and run panes")
