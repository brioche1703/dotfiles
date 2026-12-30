local M = {}

local function file_path(absolute)
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" or vim.bo.buftype ~= "" then
		return nil
	end
	path = vim.fs.normalize(path)
	if absolute then
		return path
	end

	local dir = vim.fs.normalize(vim.fn.getcwd())
	local prefix = ""
	while dir do
		local relative = vim.fs.relpath(dir, path)
		if relative then
			return prefix .. relative
		end
		local parent = vim.fs.dirname(dir)
		if parent == dir then
			break
		end
		dir = parent
		prefix = prefix .. "../"
	end
	return path -- Different Windows drives have no relative path.
end

function M.copy_path(absolute)
	local path = file_path(absolute)
	if not path then
		return vim.notify("No file path for this buffer", vim.log.levels.WARN)
	end
	local text = path .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", text)
	vim.notify(text)
end

local languages = { typescriptreact = "tsx", javascriptreact = "jsx", typescript = "ts", javascript = "js" }

function M.copy_code()
	local first, last = vim.fn.getpos("v"), vim.fn.getpos(".")
	local lines = vim.fn.getregion(first, last, { type = vim.fn.mode(), exclusive = vim.o.selection == "exclusive" })
	local text = table.concat(lines, "\n")
	local fence = "```"
	for ticks in text:gmatch("```+") do
		if #ticks >= #fence then
			fence = ticks .. "`"
		end
	end
	local lang = languages[vim.bo.filetype] or vim.bo.filetype
	local file = vim.json.encode(file_path(false) or "[No Name]")
	local header = ("%s%s filename=%s line=%d"):format(fence, lang, file, math.min(first[2], last[2]))
	vim.fn.setreg("+", table.concat({ header, text, fence }, "\n"))
	vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
end

function M.open_package()
	local root = vim.fs.root(0, "package.json") or vim.fs.root(vim.fn.getcwd(), "package.json")
	if not root then
		return vim.notify("No package.json found", vim.log.levels.WARN)
	end

	local buf = vim.fn.bufadd(vim.fs.joinpath(root, "package.json"))
	vim.fn.bufload(buf)
	local width, height = math.floor(vim.o.columns * 0.8), math.floor(vim.o.lines * 0.8)
	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = math.floor((vim.o.columns - width - 2) / 2),
		row = math.floor((vim.o.lines - height - 2) / 2),
		border = "rounded",
	})

	local previous = {}
	for _, key in ipairs({ "q", "<Esc>" }) do
		previous[key] = vim.fn.maparg(key, "n", false, true)
		vim.keymap.set("n", key, "<Cmd>close<CR>", { buffer = buf, desc = "Close package.json" })
	end
	vim.api.nvim_create_autocmd("WinClosed", {
		pattern = tostring(win),
		once = true,
		callback = function()
			if vim.api.nvim_buf_is_valid(buf) then
				vim.api.nvim_buf_call(buf, function()
					for key, mapping in pairs(previous) do
						vim.keymap.del("n", key, { buffer = buf })
						if mapping.buffer == 1 then
							vim.fn.mapset("n", false, mapping)
						end
					end
				end)
			end
		end,
	})
end

return M
