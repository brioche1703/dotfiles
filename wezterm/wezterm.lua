local wezterm = require("wezterm")
local config = wezterm.config_builder()

local act = wezterm.action
config.window_background_opacity = 0.70
config.text_background_opacity = 0.70
config.win32_system_backdrop = "Acrylic"

-- Remove the standard title bar but keep resize support
--config.window_decorations = "RESIZE"
config.window_decorations = "INTEGRATED_BUTTONS|RESIZE"

-- Space between the terminal text and the window edges
config.window_padding = {
	left = 12,
	right = 12,
	top = 10,
	bottom = 8,
}

-- Font appearance
config.font = wezterm.font("JetBrainsMono Nerd Font")
config.font_size = 11.0
config.line_height = 1.1

-- Cursor
config.default_cursor_style = "BlinkingBar"
config.cursor_blink_rate = 600

-- Tabs
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true
config.tab_bar_at_bottom = false

-- Default shell
config.default_prog = {
	"pwsh.exe",
}

-- Leader key (Ctrl+a)
config.leader = {
	key = "a",
	mods = "CTRL",
	timeout_milliseconds = 1000,
}

config.keys = {
	-- Split panes
	{
		key = "-",
		mods = "LEADER",
		action = act.SplitVertical({ domain = "CurrentPaneDomain" }),
	},
	{
		key = "\\",
		mods = "LEADER",
		action = act.SplitHorizontal({ domain = "CurrentPaneDomain" }),
	},

	-- Navigate panes with hjkl
	{
		key = "h",
		mods = "ALT",
		action = act.ActivatePaneDirection("Left"),
	},
	{
		key = "j",
		mods = "ALT",
		action = act.ActivatePaneDirection("Down"),
	},
	{
		key = "k",
		mods = "ALT",
		action = act.ActivatePaneDirection("Up"),
	},
	{
		key = "l",
		mods = "ALT",
		action = act.ActivatePaneDirection("Right"),
	},
}

return config
