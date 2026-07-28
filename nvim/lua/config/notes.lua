local M = {}

local configured_notes_root = vim.env.NOTES_DIR

if configured_notes_root == nil or configured_notes_root == "" then
	configured_notes_root = "~/Dev/Notes"
end

local notes_root = vim.fn.expand(configured_notes_root):gsub("[/\\]$", "")
local templates_dir = notes_root .. "/Templates"

local function open_file(path)
	vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
	vim.cmd.edit(vim.fn.fnameescape(path))
end

local function clean_filename(name)
	name = vim.trim(name)
	name = name:gsub('[<>:"/\\|?*]', "")
	name = name:gsub("%s+", "_")

	return name
end

local function display_title(filename)
	return filename:gsub("_", " ")
end

local function apply_template(template_name, variables)
	local template_path = templates_dir .. "/" .. template_name

	if vim.fn.filereadable(template_path) ~= 1 then
		vim.notify("Template not found: " .. template_path, vim.log.levels.ERROR)
		return
	end

	local lines = vim.fn.readfile(template_path)

	for index, line in ipairs(lines) do
		for key, value in pairs(variables or {}) do
			line = line:gsub("{{" .. key .. "}}", value)
		end

		lines[index] = line
	end

	vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
	vim.cmd("normal! gg")
end

local function open_with_template(path, template_name, variables)
	local exists = vim.fn.filereadable(path) == 1

	open_file(path)

	if not exists then
		apply_template(template_name, variables)
	end
end

-- Personal daily note
function M.daily()
	local date = os.date("%Y-%m-%d")
	local path = notes_root .. "/Daily/" .. date .. ".md"

	open_with_template(path, "daily.md", {
		date = date,
		title = date,
	})
end

-- Work daily note
function M.work_daily()
	local date = os.date("%Y-%m-%d")
	local path = notes_root .. "/Work/Daily/" .. date .. ".md"

	open_with_template(path, "work_daily.md", {
		date = date,
		title = date,
	})
end

-- Work meeting note
function M.meeting()
	local input = vim.fn.input("Meeting name: ")

	if vim.trim(input) == "" then
		return
	end

	local filename = clean_filename(input)
	local title = display_title(filename)
	local date = os.date("%Y-%m-%d")

	local path = string.format("%s/Work/Meetings/%s_%s.md", notes_root, date, filename)

	open_with_template(path, "meeting.md", {
		date = date,
		title = title,
	})
end

-- Work knowledge note
function M.knowledge()
	local input = vim.fn.input("Knowledge note: ")

	if vim.trim(input) == "" then
		return
	end

	local filename = clean_filename(input)
	local title = display_title(filename)
	local date = os.date("%Y-%m-%d")

	local path = string.format("%s/Work/Knowledge/%s.md", notes_root, filename)

	open_with_template(path, "knowledge.md", {
		date = date,
		title = title,
	})
end

-- Simple note
function M.note()
	local input = vim.fn.input("Note name: ")

	if vim.trim(input) == "" then
		return
	end

	local filename = clean_filename(input)
	local title = display_title(filename)
	local date = os.date("%Y-%m-%d")

	local path = string.format("%s/%s.md", notes_root, filename)

	open_with_template(path, "note.md", {
		date = date,
		title = title,
	})
end

-- Master task list
function M.tasks()
	local path = notes_root .. "/Tasks.md"

	if vim.fn.filereadable(path) ~= 1 then
		vim.fn.mkdir(notes_root, "p")
		vim.fn.writefile({
			"# Today",
			"",
			"- [ ] ",
			"",
			"---",
			"",
			"# Work",
			"",
			"- [ ] ",
			"",
			"---",
			"",
			"# Personal",
			"",
			"- [ ] ",
			"",
			"---",
			"",
			"# Later",
			"",
			"- [ ] ",
		}, path)
	end

	open_file(path)
end

-- Find any note by filename
function M.find()
	require("telescope.builtin").find_files({
		cwd = notes_root,
		prompt_title = "Find Notes",
		hidden = false,
	})
end

-- Search inside all notes
function M.search()
	require("telescope.builtin").live_grep({
		cwd = notes_root,
		prompt_title = "Search Notes",
	})
end

-- Find work knowledge notes
function M.find_knowledge()
	require("telescope.builtin").find_files({
		cwd = notes_root .. "/Work/Knowledge",
		prompt_title = "Work Knowledge",
	})
end

-- Find work meeting notes
function M.find_meetings()
	require("telescope.builtin").find_files({
		cwd = notes_root .. "/Work/Meetings",
		prompt_title = "Work Meetings",
	})
end

return M
