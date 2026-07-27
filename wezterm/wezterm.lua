local wezterm = require("wezterm")
local config = wezterm.config_builder()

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

return config
