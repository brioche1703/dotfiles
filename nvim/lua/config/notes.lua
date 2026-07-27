local M = {}

local vault = vim.fn.expand("~/Dev/Notes")

local function sanitize_filename(value)
	return value:gsub('[<>:"/\\|?*]', ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
end

local function ensure_directory(path)
	if vim.fn.isdirectory(path) == 0 then
		vim.fn.mkdir(path, "p")
	end
end

local function create_note(folder, template, title)
	title = sanitize_filename(title)

	if title == "" then
		vim.notify("Note title cannot be empty", vim.log.levels.WARN)
		return
	end

	local directory = vault .. "/" .. folder
	ensure_directory(directory)

	local filename = os.date("%Y-%m-%d") .. " " .. title .. ".md"
	local path = directory .. "/" .. filename

	if vim.fn.filereadable(path) == 1 then
		vim.cmd.edit(vim.fn.fnameescape(path))
		return
	end

	vim.cmd.edit(vim.fn.fnameescape(path))

	-- Load Obsidian before applying its template.
	vim.cmd("Lazy load obsidian.nvim")
	vim.cmd("ObsidianTemplate " .. vim.fn.fnameescape(template))
end

local function prompt_for_note(folder, template, prompt)
	vim.ui.input({
		prompt = prompt,
	}, function(title)
		if not title then
			return
		end

		create_note(folder, template, title)
	end)
end

function M.daily()
	vim.cmd("ObsidianToday")
end

function M.meeting()
	prompt_for_note("Meetings", "meeting.md", "Meeting title: ")
end

function M.inbox()
	prompt_for_note("Inbox", "note.md", "Inbox note title: ")
end

function M.japanese()
	prompt_for_note("Projects/Japanese", "note.md", "Japanese note title: ")
end

function M.petanque()
	prompt_for_note("Projects/Petanque", "note.md", "Pétanque note title: ")
end

function M.work()
	prompt_for_note("Projects/Work", "note.md", "Work note title: ")
end

function M.knowledge()
	prompt_for_note("Knowledge", "note.md", "Knowledge note title: ")
end

function M.find()
	vim.cmd("ObsidianQuickSwitch")
end

function M.search()
	vim.cmd("ObsidianSearch")
end

function M.tasks()
	vim.cmd.edit(vim.fn.expand("~/Dev/Notes/Tasks.md"))
end

return M
