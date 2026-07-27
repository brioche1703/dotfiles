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

vim.keymap.set("n", "<leader>nd", "<cmd>ObsidianToday<CR>", {
	desc = "Today's note",
})

vim.keymap.set("n", "<leader>nn", "<cmd>ObsidianQuickSwitch<CR>", {
	desc = "Find note",
})

vim.keymap.set("n", "<leader>nt", "<cmd>ObsidianNew<CR>", {
	desc = "New note",
})

vim.keymap.set("n", "<leader>ns", "<cmd>ObsidianSearch<CR>", {
	desc = "Search notes",
})

vim.keymap.set("n", "<leader>ni", function()
	vim.cmd("cd ~/Dev/Notes/Inbox")
	vim.cmd("Neotree")
end, {
	desc = "Inbox",
})

local notes = require("config.notes")

vim.keymap.set("n", "<leader>nd", notes.daily, {
	desc = "Today's daily note",
})

vim.keymap.set("n", "<leader>nm", notes.meeting, {
	desc = "New meeting note",
})

vim.keymap.set("n", "<leader>ni", notes.inbox, {
	desc = "New inbox note",
})

vim.keymap.set("n", "<leader>nj", notes.japanese, {
	desc = "New Japanese note",
})

vim.keymap.set("n", "<leader>np", notes.petanque, {
	desc = "New Pétanque note",
})

vim.keymap.set("n", "<leader>nw", notes.work, {
	desc = "New work note",
})

vim.keymap.set("n", "<leader>nk", notes.knowledge, {
	desc = "New knowledge note",
})

vim.keymap.set("n", "<leader>nf", notes.find, {
	desc = "Find note",
})

vim.keymap.set("n", "<leader>ns", notes.search, {
	desc = "Search notes",
})

vim.keymap.set("n", "<leader>nt", notes.tasks, {
	desc = "Open Tasks",
})
