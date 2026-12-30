require("gitsigns").setup()
require("mini.diff").setup({
	view = { overlay_style = "hunk" },
	mappings = { goto_next = "", goto_prev = "" },
})
require("codediff").setup({
	explorer = {
		view_mode = "tree",
		width = 50,
		auto_open_on_cursor = true,
		line_stats = { enabled = true },
	},
	diff = { compact = true, compact_context_lines = 8, compact_sync_folds = true },
})
require("gitlinker").setup()

local M = {}
local terminals = {}

function M.return_to_editor(win, encoded_path)
	local terminal = terminals[win]
	if not vim.api.nvim_win_is_valid(win) then
		return vim.notify("The original window has closed", vim.log.levels.WARN)
	end

	vim.cmd.stopinsert()
	vim.api.nvim_set_current_win(win)
	if encoded_path then
		vim.cmd.edit({ args = { vim.base64.decode(encoded_path) }, magic = { file = false, bar = false } })
	end
	if terminal and terminal:valid() then
		local channel = vim.bo[terminal.buf].channel
		terminal:hide()
		if channel > 0 then
			vim.defer_fn(function()
				if vim.fn.jobwait({ channel }, 0)[1] == -1 then
					vim.api.nvim_chan_send(channel, "q")
				end
			end, 150)
		end
	end
end

function M.lazygit()
	local dir = vim.fs.normalize("~/.config/lazygit")
	if vim.fn.has("win32") == 1 then
		dir = vim.fs.joinpath(vim.env.LOCALAPPDATA, "lazygit")
	end
	local theme = vim.fn.stdpath("cache") .. "/lazygit-theme.yml"
	local editor = { editPreset = "" }
	if vim.fn.has("win32") == 1 then
		editor.edit = ('powershell.exe -NoProfile -File "%s/edit.ps1" {{filename}}'):format(dir)
	end
	terminals[vim.api.nvim_get_current_win()] = Snacks.lazygit({
		configure = true,
		config = { os = editor },
		theme = { activeBorderColor = { fg = "WarningMsg", bold = true } },
		theme_path = theme,
		env = {
			TCELL_NEGOTIATE = "disable",
			TCELL_KEYBOARD_PROTOCOL = vim.fn.has("win32") == 1 and "win32" or nil,
			LG_CONFIG_FILE = dir .. "/config.yml," .. theme,
			NVIM_LAZYGIT_WIN = tostring(vim.api.nvim_get_current_win()),
		},
	})
end

return M
