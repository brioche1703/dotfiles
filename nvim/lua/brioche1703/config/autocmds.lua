local group = vim.api.nvim_create_augroup("Brioche1703Editing", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,
	desc = "Flash yanked text",
	callback = function()
		if vim.v.event.operator == "y" then
			vim.hl.hl_op()
		end
	end,
})

vim.api.nvim_create_autocmd({ "WinEnter", "WinLeave" }, {
	group = group,
	desc = "Show the cursor line only in the active window",
	callback = function(event)
		vim.wo.cursorline = event.event == "WinEnter"
	end,
})
