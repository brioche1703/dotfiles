return {
    {
        "folke/which-key.nvim",
        event = "VeryLazy",

        opts = {
            preset = "modern",

            delay = 300,

            spec = {
                { "<leader>f", group = "Find" },
                { "<leader>g", group = "Git" },
                { "<leader>h", group = "Hunks" },
                { "<leader>l", group = "LSP" },
                { "<leader>w", desc = "Save" },
                { "<leader>q", desc = "Quit" },
                { "<leader>e", desc = "Explorer" },
            },
        },
    },
}