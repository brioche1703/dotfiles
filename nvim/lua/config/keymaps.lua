local map = vim.keymap.set

-- Exit insert mode
map("i", "kj", "<Esc>", {
	desc = "Exit insert mode",
})

-- Save and quit
map("n", "<leader>w", "<cmd>write<CR>", {
	desc = "Save file",
})

map("n", "<leader>q", "<cmd>quit<CR>", {
	desc = "Quit window",
})

-- Clear search highlighting
map("n", "<Esc>", "<cmd>nohlsearch<CR>", {
	desc = "Clear search highlighting",
})

-- Window navigation
map("n", "<C-h>", "<C-w>h", {
	desc = "Move to left window",
})

map("n", "<C-j>", "<C-w>j", {
	desc = "Move to lower window",
})

map("n", "<C-k>", "<C-w>k", {
	desc = "Move to upper window",
})

map("n", "<C-l>", "<C-w>l", {
	desc = "Move to right window",
})

-- Keep selected text selected after indentation
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Move selected lines
map("v", "J", ":move '>+1<CR>gv=gv", {
	desc = "Move selection down",
})

map("v", "K", ":move '<-2<CR>gv=gv", {
	desc = "Move selection up",
})

vim.keymap.set("n", "gd", vim.lsp.buf.definition, {
	desc = "Go to definition",
})

vim.keymap.set("n", "gD", vim.lsp.buf.declaration, {
	desc = "Go to declaration",
})

vim.keymap.set("n", "gr", vim.lsp.buf.references, {
	desc = "Show references",
})

vim.keymap.set("n", "gi", vim.lsp.buf.implementation, {
	desc = "Go to implementation",
})

vim.keymap.set("n", "gh", "<cmd>ClangdTypeHierarchy<CR>", {
	desc = "Show C++ type hierarchy",
})

vim.keymap.set("n", "K", vim.lsp.buf.hover, {
	desc = "Hover documentation",
})

vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, {
	desc = "Rename symbol",
})

vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, {
	desc = "Code action",
})

vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, {
	desc = "Show diagnostic",
})

vim.keymap.set("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, {
	desc = "Previous diagnostic",
})

vim.keymap.set("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, {
	desc = "Next diagnostic",
})

vim.api.nvim_create_user_command("LspRestart", function(opts)
	local name = opts.args ~= "" and opts.args or nil
	for _, client in ipairs(vim.lsp.get_clients({ name = name })) do
		client:stop(true)
	end
	vim.defer_fn(function()
		vim.cmd("edit")
	end, 100)
end, {
	nargs = "?",
	complete = function()
		return vim.tbl_map(function(client)
			return client.name
		end, vim.lsp.get_clients())
	end,
	desc = "Restart active LSP clients",
})

-- NOTES
local notes = require("config.notes")

vim.keymap.set("n", "<leader>n", notes.home, {
	desc = "Notes",
})

vim.keymap.set("n", "<leader>nd", notes.daily, {
	desc = "Daily note",
})

vim.keymap.set("n", "<leader>ny", notes.previous_daily, {
	desc = "Previous daily note",
})

vim.keymap.set("n", "<leader>nn", notes.note, {
	desc = "New simple note",
})

vim.keymap.set("n", "<leader>nm", notes.meeting, {
	desc = "New work meeting",
})

vim.keymap.set("n", "<leader>nf", notes.find, {
	desc = "Find notes",
})

vim.keymap.set("n", "<leader>ns", notes.search, {
	desc = "Search notes",
})

vim.keymap.set("n", "<leader>nr", notes.recent, {
	desc = "Recent notes",
})

vim.keymap.set("n", "<leader>nh", notes.search_headings, {
	desc = "Search note headings",
})

vim.keymap.set("n", "<leader>nT", notes.search_tasks, {
	desc = "Search note tasks",
})

vim.keymap.set("n", "<leader>ni", notes.search_images, {
	desc = "Search note images",
})

vim.keymap.set("n", "<leader>ne", notes.explorer, {
	desc = "Notes explorer",
})

vim.keymap.set("n", "<leader>nt", notes.tasks, {
	desc = "Tasks",
})

vim.keymap.set("n", "<leader>wd", notes.work_daily, {
	desc = "Work daily note",
})

vim.keymap.set("n", "<leader>wm", notes.meeting, {
	desc = "New work meeting",
})

vim.keymap.set("n", "<leader>wf", notes.find_meetings, {
	desc = "Find work meetings",
})

vim.keymap.set("n", "<leader>ws", notes.search_work, {
	desc = "Search work notes",
})

vim.keymap.set("n", "<leader>wk", notes.knowledge, {
	desc = "New work knowledge note",
})

vim.keymap.set("n", "<leader>wK", notes.find_knowledge, {
	desc = "Find work knowledge",
})
-- ------------------------------------------------
