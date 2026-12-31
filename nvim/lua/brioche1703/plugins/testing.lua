local cmake = require("cmake-tools")
local neotest = require("neotest")
local Path = require("plenary.path")
local fallback_root =
	require("neotest.lib").files.match_root_pattern("CMakePresets.json", "build", ".git", "CMakeLists.txt")
local gtest = require("neotest-gtest").setup({
	debug_adapter = "lldb-dap",
	root = function(path)
		local cwd = cmake.get_config().cwd
		if cwd and vim.fs.relpath(cwd, path) and vim.uv.fs_stat(vim.fs.joinpath(cwd, "CMakeLists.txt")) then
			return cwd
		end
		return fallback_root(path)
	end,
})

-- The adapter uses the project path as a JSON filename. Windows drive colons
-- and separators cannot appear in that filename.
if vim.fn.has("win32") == 1 then
	local utils = require("neotest-gtest.utils")
	utils.encode_path = function(path)
		return vim.fn.sha256(utils.normalize_path(path))
	end
end

local function absolute(base, path)
	if not Path:new(path):is_absolute() then
		path = vim.fs.joinpath(base, path)
	end
	return vim.fs.normalize(path)
end

-- Use the active CMake file API reply, including presets and nested build dirs.
local function configure_tests(tree)
	local project = cmake.get_config()
	local root = tree:root():data().path
	if not cmake.is_cmake_project() or vim.fs.normalize(root) ~= vim.fs.normalize(project.cwd) then
		return
	end
	local build = project:build_directory_path()
	local binaries = {}
	for _, target in pairs(cmake.get_model_info() or {}) do
		if type(target) == "table" and target.type == "EXECUTABLE" and target.artifacts and target.artifacts[1] then
			local exe = absolute(build, target.artifacts[1].path)
			for _, source in ipairs(target.sources or {}) do
				local path = absolute(project.cwd, source.path)
				if binaries[path] ~= nil and binaries[path] ~= exe then
					binaries[path] = false -- Leave ambiguous targets to :ConfigureGtest.
				else
					binaries[path] = exe
				end
			end
		end
	end

	local registry = require("neotest-gtest.executables.global_registry"):for_dir(root)
	for _, node in tree:root():iter_nodes() do
		local file = node:data()
		if file.type == "file" then
			local exe = binaries[vim.fs.normalize(file.path)]
			if exe and registry:configured_executable_for(file.id) ~= exe then
				registry:update_executable(file.id, exe)
			end
		end
	end
end

local build_spec = gtest.build_spec
gtest.build_spec = function(args)
	require("nio").scheduler()
	configure_tests(args.tree)
	return build_spec(args)
end

neotest.setup({
	adapters = { gtest },
	diagnostic = { enabled = true },
	output = { open_on_run = "short" },
})
