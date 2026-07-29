local M = {}

local configured_notes_root = vim.env.NOTES_DIR

if configured_notes_root == nil or configured_notes_root == "" then
	configured_notes_root = "~/Dev/Notes"
end

local notes_root = vim.fn.expand(configured_notes_root):gsub("[/\\]$", "")
local templates_dir = notes_root .. "/Templates"

local function note_picker()
	return require("telescope.builtin")
end

local function open_file(path)
	vim.fn.mkdir(vim.fn.fnamemodify(path, ":h"), "p")
	vim.cmd.edit(vim.fn.fnameescape(path))

	return vim.api.nvim_get_current_buf()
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

local function escape_pattern(text)
	return text:gsub("([^%w])", "%%%1")
end

local function split_lines(text)
	text = text:gsub("\r\n", "\n")

	if text == "" then
		return {}
	end

	return vim.split(text, "\n", { plain = true })
end

local function section(content, heading)
	local lines = split_lines(content)
	local start_index = nil

	for index, line in ipairs(lines) do
		if vim.trim(line) == "## " .. heading then
			start_index = index
			break
		end
	end

	if start_index == nil then
		return "- [ ]"
	end

	local end_index = #lines + 1

	for index = start_index + 1, #lines do
		if lines[index]:sub(1, 3) == "## " then
			end_index = index
			break
		end
	end

	local body = vim.trim(table.concat(vim.list_slice(lines, start_index + 1, end_index - 1), "\n"))

	if body == "" then
		return "- [ ]"
	end

	return body
end

local function previous_date(date)
	local year, month, day = date:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
	local timestamp = os.time({
		year = tonumber(year),
		month = tonumber(month),
		day = tonumber(day),
		hour = 12,
	})

	return os.date("%Y-%m-%d", timestamp - 86400)
end

local function read_note(path)
	if vim.fn.filereadable(path) ~= 1 then
		return ""
	end

	return table.concat(vim.fn.readfile(path), "\n")
end

local function apply_template(bufnr, template_name, variables)
	local template_path = templates_dir .. "/" .. template_name

	if vim.fn.filereadable(template_path) ~= 1 then
		vim.notify("Template not found: " .. template_path, vim.log.levels.ERROR)
		return
	end

	local content = table.concat(vim.fn.readfile(template_path), "\n")

	for key, value in pairs(variables or {}) do
		content = content:gsub("{{" .. escape_pattern(key) .. "}}", function()
			return value
		end)
	end

	local lines = split_lines(content)
	vim.bo[bufnr].modifiable = true
	vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)

	vim.cmd("normal! gg")
end

local function open_with_template(path, template_name, variables)
	local exists = vim.fn.filereadable(path) == 1

	local bufnr = open_file(path)

	if not exists then
		apply_template(bufnr, template_name, variables)
	end
end

-- Personal daily note
function M.daily()
	local date = os.date("%Y-%m-%d")
	local path = notes_root .. "/Daily/" .. date .. ".md"
	local previous_content = read_note(notes_root .. "/Daily/" .. previous_date(date) .. ".md")

	open_with_template(path, "daily.md", {
		date = date,
		title = date,
		yesterday_goals = section(previous_content, "🎯 Today's Goals"),
		yesterday_yesterday_goals = section(previous_content, "🎯 Yesterday's Goals"),
		other = section(previous_content, "📅 Other"),
	})
end

-- Most recent personal daily note before today
function M.previous_daily()
	local today = os.date("%Y-%m-%d")
	local daily_dir = notes_root .. "/Daily"
	local files = vim.fn.glob(daily_dir .. "/*.md", false, true)
	local previous = nil

	for _, file in ipairs(files) do
		local date = vim.fn.fnamemodify(file, ":t:r")

		if date:match("^%d%d%d%d%-%d%d%-%d%d$") and date < today then
			if previous == nil or date > previous.date then
				previous = {
					date = date,
					path = file,
				}
			end
		end
	end

	if previous == nil then
		vim.notify("No previous daily note found", vim.log.levels.WARN)
		return
	end

	open_file(previous.path)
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

-- Notes command center
function M.home()
	local actions = {
		{ label = "Today", run = M.daily },
		{ label = "Tasks", run = M.tasks },
		{ label = "New note", run = M.note },
		{ label = "Work daily", run = M.work_daily },
		{ label = "New meeting", run = M.meeting },
		{ label = "Knowledge note", run = M.knowledge },
		{ label = "Recent notes", run = M.recent },
		{ label = "Find notes", run = M.find },
		{ label = "Search notes", run = M.search },
		{ label = "Search headings", run = M.search_headings },
		{ label = "Search tasks", run = M.search_tasks },
		{ label = "Search images", run = M.search_images },
		{ label = "Work search", run = M.search_work },
		{ label = "Notes explorer", run = M.explorer },
	}

	vim.ui.select(actions, {
		prompt = "Notes",
		format_item = function(item)
			return item.label
		end,
	}, function(choice)
		if choice then
			choice.run()
		end
	end)
end

-- Find any note by filename
function M.find()
	note_picker().find_files({
		cwd = notes_root,
		prompt_title = "Find Notes",
		hidden = false,
	})
end

-- Find recently opened notes
function M.recent()
	note_picker().oldfiles({
		cwd = notes_root,
		only_cwd = true,
		prompt_title = "Recent Notes",
	})
end

-- Search inside all notes
function M.search()
	note_picker().live_grep({
		cwd = notes_root,
		prompt_title = "Search Notes",
	})
end

-- Jump by Markdown heading
function M.search_headings()
	note_picker().live_grep({
		cwd = notes_root,
		prompt_title = "Note Headings",
		default_text = "^#+ ",
		additional_args = function()
			return {
				"--glob",
				"*.md",
			}
		end,
	})
end

-- Search task list items
function M.search_tasks()
	note_picker().live_grep({
		cwd = notes_root,
		prompt_title = "Note Tasks",
		default_text = "- \\[[ xX]\\]",
		additional_args = function()
			return {
				"--glob",
				"*.md",
			}
		end,
	})
end

-- Search embedded image references
function M.search_images()
	note_picker().live_grep({
		cwd = notes_root,
		prompt_title = "Note Images",
		default_text = "!\\[",
		additional_args = function()
			return {
				"--glob",
				"*.md",
			}
		end,
	})
end

-- Search inside work notes
function M.search_work()
	note_picker().live_grep({
		cwd = notes_root .. "/Work",
		prompt_title = "Search Work Notes",
	})
end

-- Open the file explorer at the notes root
function M.explorer()
	vim.cmd("Neotree dir=" .. vim.fn.fnameescape(notes_root) .. " reveal=true")
end

-- Find work knowledge notes
function M.find_knowledge()
	note_picker().find_files({
		cwd = notes_root .. "/Work/Knowledge",
		prompt_title = "Work Knowledge",
	})
end

-- Find work meeting notes
function M.find_meetings()
	note_picker().find_files({
		cwd = notes_root .. "/Work/Meetings",
		prompt_title = "Work Meetings",
	})
end

return M
