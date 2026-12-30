local map = vim.keymap.set

map("i", "kj", "<Esc>", { desc = "Exit insert mode" })

map({ "n", "x" }, "x", '"_x', { desc = "Delete without copying" })
map({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without copying" })
map({ "n", "x" }, "<leader>c", '"_c', { desc = "Change without copying" })
map("n", "<leader>p", "p", { desc = "Paste without changing the register" })
map("x", "<leader>p", '"_dP', { desc = "Replace selection without copying" })
map("n", "db", '"_db', { desc = "Delete word backwards without copying" })

map("n", "+", "<C-a>", { desc = "Increment number" })
map("n", "-", "<C-x>", { desc = "Decrement number" })
map("n", "<C-a>", "ggVG", { desc = "Select all" })

map("n", "te", "<Cmd>tabedit<CR>", { desc = "Open new tab" })
map("n", "<S-Tab>", "gT", { desc = "Previous tab" })

map("n", "ss", "<Cmd>split<CR>", { desc = "Split horizontally" })
map("n", "sv", "<Cmd>vsplit<CR>", { desc = "Split vertically" })
map("n", "sh", "<C-w>h", { desc = "Move to left window" })
map("n", "sj", "<C-w>j", { desc = "Move to lower window" })
map("n", "sk", "<C-w>k", { desc = "Move to upper window" })
map("n", "sl", "<C-w>l", { desc = "Move to right window" })
map("n", "<C-Left>", "<Cmd>vertical resize -2<CR>", { desc = "Decrease window width" })
map("n", "<C-Right>", "<Cmd>vertical resize +2<CR>", { desc = "Increase window width" })
map("n", "<C-Up>", "<Cmd>resize +2<CR>", { desc = "Increase window height" })
map("n", "<C-Down>", "<Cmd>resize -2<CR>", { desc = "Decrease window height" })
map("n", "s=", "<C-w>=", { desc = "Equalize splits" })

map("n", "<leader>o", "o<Esc>^Da", { desc = "Open line below without comment" })
map("n", "<leader>O", "O<Esc>^Da", { desc = "Open line above without comment" })

local function close_hidden_buffers()
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.fn.buflisted(buf) == 1 and not vim.bo[buf].modified and #vim.fn.win_findbuf(buf) == 0 then
			local ok, err = pcall(vim.api.nvim_buf_delete, buf, {})
			if not ok then
				vim.notify(err, vim.log.levels.WARN)
			end
		end
	end
end

map("n", "<leader>bd", close_hidden_buffers, { desc = "Close unmodified hidden buffers" })

local agent = Brioche1703.agent
map("n", "<leader>yf", function()
	agent.copy_path(false)
end, { desc = "Copy relative file path and line" })
map("n", "<leader>yp", function()
	agent.copy_path(true)
end, { desc = "Copy absolute file path and line" })
map("x", "<leader>cc", agent.copy_code, { desc = "Copy selection as Markdown code block" })
map("n", "<leader>j", agent.open_package, { desc = "Open project package.json" })
