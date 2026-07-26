local group = vim.api.nvim_create_augroup("UserLspConfig", {
    clear = true,
})

vim.api.nvim_create_autocmd("LspAttach", {
    group = group,

    callback = function(event)
        local opts = function(description)
            return {
                buffer = event.buf,
                desc = description,
            }
        end

	-- Quickly exit Insert mode
	vim.keymap.set("i", "kj", "<Esc>", {
		desc = "Exit Insert Mode",
	})

	-- Better window navigation
	vim.keymap.set("n", "<C-h>", "<C-w>h")
	vim.keymap.set("n", "<C-j>", "<C-w>j")
	vim.keymap.set("n", "<C-k>", "<C-w>k")
	vim.keymap.set("n", "<C-l>", "<C-w>l")

	-- Clear search highlighting
	vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

	-- Save quickly
	vim.keymap.set("n", "<leader>w", "<cmd>w<CR>")

	-- Quit
	vim.keymap.set("n", "<leader>q", "<cmd>q<CR>")

        vim.keymap.set(
            "n",
            "gd",
            vim.lsp.buf.definition,
            opts("Go to definition")
        )

        vim.keymap.set(
            "n",
            "gD",
            vim.lsp.buf.declaration,
            opts("Go to declaration")
        )

        vim.keymap.set(
            "n",
            "gr",
            vim.lsp.buf.references,
            opts("Find references")
        )

        vim.keymap.set(
            "n",
            "K",
            vim.lsp.buf.hover,
            opts("Show documentation")
        )

        vim.keymap.set(
            "n",
            "<leader>rn",
            vim.lsp.buf.rename,
            opts("Rename symbol")
        )

        vim.keymap.set(
            { "n", "v" },
            "<leader>ca",
            vim.lsp.buf.code_action,
            opts("Code action")
        )

        vim.keymap.set(
            "n",
            "[d",
            vim.diagnostic.goto_prev,
            opts("Previous diagnostic")
        )

        vim.keymap.set(
            "n",
            "]d",
            vim.diagnostic.goto_next,
            opts("Next diagnostic")
        )

        vim.keymap.set(
            "n",
            "<leader>dd",
            vim.diagnostic.open_float,
            opts("Show diagnostic")
        )
    end,
})
