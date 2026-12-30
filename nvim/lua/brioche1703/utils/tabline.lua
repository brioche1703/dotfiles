local M = {}

local function highlights()
	local colors = require("solarized-osaka.colors").setup()
	vim.api.nvim_set_hl(0, "TabLineSel", { fg = colors.base4, bg = colors.yellow, bold = true })
	vim.api.nvim_set_hl(0, "TabLine", { fg = colors.base0, bg = colors.base02 })
	vim.api.nvim_set_hl(0, "TabLineSelEdge", { fg = colors.yellow, bg = "NONE" })
	vim.api.nvim_set_hl(0, "TabLineEdge", { fg = colors.base02, bg = "NONE" })
	vim.api.nvim_set_hl(0, "TabLineFill", { bg = "NONE" })
end

local function label(buf)
	local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buf), ":t")
	local prefix = vim.bo[buf].modified and "[+] " or ""
	if vim.bo[buf].filetype == "oil" then
		local dir = require("oil").get_current_dir(buf)
		local path = dir and vim.fn.fnamemodify(vim.fs.normalize(dir), ":~"):gsub([[\]], "/") or name
		local length = vim.fn.strchars(path)
		if length > 20 then
			path = "..." .. vim.fn.strcharpart(path, length - 17)
		end
		return prefix .. path:gsub("%%", "%%%%")
	end
	if vim.bo[buf].buftype == "terminal" then
		return prefix .. "[Terminal]"
	elseif name == "" then
		return prefix .. "[No Name]"
	end

	local icon = MiniIcons.get("file", name)
	if vim.fn.strchars(name) > 20 then
		name = vim.fn.strcharpart(name, 0, 17) .. "..."
	end
	return prefix .. icon .. " " .. name:gsub("%%", "%%%%")
end

function M.render()
	local tabs = {}
	local current = vim.api.nvim_get_current_tabpage()
	for i, tab in ipairs(vim.api.nvim_list_tabpages()) do
		local buf = vim.api.nvim_win_get_buf(vim.api.nvim_tabpage_get_win(tab))
		local group = tab == current and "TabLineSel" or "TabLine"
		local edge = "%#" .. group .. "Edge#"
		tabs[i] = "%" .. i .. "T" .. edge .. "%#" .. group .. "#   " .. label(buf) .. "   " .. edge .. "%T"
	end
	return table.concat(tabs) .. "%#TabLineFill#"
end

function M.setup()
	highlights()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("Brioche1703Tabline", { clear = true }),
		callback = highlights,
	})
	vim.opt.showtabline = 1
	vim.opt.tabline = "%!v:lua.Brioche1703.tabline.render()"
end

return M
