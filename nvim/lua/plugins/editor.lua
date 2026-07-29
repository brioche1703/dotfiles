local configured_notes_root = vim.env.NOTES_DIR

if configured_notes_root == nil or configured_notes_root == "" then
	configured_notes_root = "~/Dev/Notes"
end

local notes_root = vim.fn.expand(configured_notes_root):gsub("[/\\]$", "")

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

local function read_previous_daily_section(heading)
	local previous = os.date("%Y-%m-%d", os.time() - 86400)
	local path = notes_root .. "/Daily/" .. previous .. ".md"

	if vim.fn.filereadable(path) ~= 1 then
		return "- [ ]"
	end

	return section(table.concat(vim.fn.readfile(path), "\n"), heading)
end

return {
	{
		"windwp/nvim-autopairs",
		config = true,
	},

	{
		"nvim-mini/mini.surround",
		version = false,
		opts = {},
	},

	{
		"numToStr/Comment.nvim",
		config = true,
	},

	{
		"HakonHarnes/img-clip.nvim",
		event = "VeryLazy",
		opts = {
			default = {
				relative_to_current_file = true,
				dir_path = "attachments",
				prompt_for_file_name = false,
				use_absolute_path = false,
			},
		},
		keys = {
			{
				"<leader>pi",
				"<cmd>PasteImage<cr>",
				desc = "Paste image",
			},
		},
	},

	{
		"epwalsh/obsidian.nvim",
		version = "*",
		cmd = {
			"ObsidianToday",
			"ObsidianNew",
			"ObsidianSearch",
			"ObsidianQuickSwitch",
			"ObsidianOpen",
			"ObsidianFollowLink",
			"ObsidianBacklinks",
			"ObsidianTemplate",
			"ObsidianNewFromTemplate",
		},
		ft = { "markdown" },
		dependencies = {
			"nvim-lua/plenary.nvim",
		},
		opts = {
			workspaces = {
				{
					name = "notes",
					path = "~/Dev/Notes",
				},
			},
			daily_notes = {
				folder = "Daily",
				date_format = "%Y-%m-%d",
				alias_format = "%B %d, %Y",
				default_tags = { "daily-notes" },
				template = "daily.md",
			},
			templates = {
				folder = "Templates",
				date_format = "%Y-%m-%d",
				time_format = "%H:%M",
				substitutions = {
					yesterday_goals = function()
						return read_previous_daily_section("🎯 Today's Goals")
					end,
					other = function()
						return read_previous_daily_section("📅 Other")
					end,
				},
			},
			completion = {
				nvim_cmp = false,
				blink = true,
				min_chars = 2,
			},
			wiki_link_func = "prepend_note_id",
			ui = {
				enable = false,
			},
		},
	},
}
