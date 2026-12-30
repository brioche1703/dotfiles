local group = vim.api.nvim_create_augroup("StartupFinder", { clear = true })
vim.api.nvim_create_autocmd("VimEnter", {
  group = group,
  callback = function()
    if vim.fn.argc() > 0 or #vim.api.nvim_list_uis() == 0
      or vim.api.nvim_buf_get_name(0) ~= "" or vim.bo.modified or vim.bo.buftype ~= ""
      or vim.fn.executable("fzf") == 0 then
      return
    end
    for _, arg in ipairs(vim.v.argv) do
      if arg == "-" or arg:match("^%+") or arg == "-c" or arg == "-S" then return end
    end

    local result = vim.fn.tempname()
    local original = vim.api.nvim_get_current_buf()
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_set_current_buf(buf)
    vim.bo.bufhidden = "wipe"
    local finder = 'rg --files --hidden -g !.git | fzf --layout=reverse --prompt="Files> "'
    if vim.fn.executable("bat") == 1 then
      finder = finder
        .. ' --preview="bat --color=always --style=numbers --paging=never --line-range=:500 -- {}"'
        .. ' --preview-window="right,55%,border-left,<90(down,55%,border-top)"'
        .. ' --bind="ctrl-o:toggle-preview,shift-up:preview-up,shift-down:preview-down"'
    end
    vim.fn.jobstart({ "cmd.exe", "/d", "/c", finder .. ' > "' .. result .. '"' }, {
      term = true,
      on_exit = vim.schedule_wrap(function(_, code)
        local file = code == 0 and vim.fn.filereadable(result) == 1 and vim.fn.readfile(result)[1]
        vim.fn.delete(result)
        if vim.api.nvim_get_current_buf() ~= buf then return end
        vim.cmd.stopinsert()
        vim.api.nvim_set_current_buf(original)
        if file then vim.cmd.edit({ args = { file } }) end
      end),
    })
    vim.cmd.startinsert()
  end,
})
