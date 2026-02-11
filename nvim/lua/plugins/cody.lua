-- Sourcegraph Cody AI plugin configuration
return {
  {
    "sourcegraph/sg.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope.nvim",
    },
    build = "nvim -l build/init.lua",
    config = function()
      require("sg").setup({
        -- Cody configuration
        enable_cody = true,

        -- Accept completions with Tab
        accept_tos = true,

        -- Download latest Cody agent on startup
        download_binaries = true,

        -- Optional: Custom keybindings (using capital C to avoid conflicts with conda keymaps)
        on_attach = function(client, bufnr)
          local opts = { buffer = bufnr, silent = true }

          -- Cody chat and tasks
          vim.keymap.set("n", "<leader>Cc", "<cmd>CodyTask<cr>",
            vim.tbl_extend("force", opts, { desc = "🤖 Cody Chat" }))

          vim.keymap.set("n", "<leader>Ct", "<cmd>CodyToggle<cr>",
            vim.tbl_extend("force", opts, { desc = "🤖 Cody Toggle" }))

          -- Explain code (normal and visual mode)
          vim.keymap.set({ "n", "v" }, "<leader>Ce", "<cmd>CodyExplain<cr>",
            vim.tbl_extend("force", opts, { desc = "🤖 Cody Explain" }))

          -- Ask Cody (normal and visual mode)
          vim.keymap.set({ "n", "v" }, "<leader>Ca", "<cmd>CodyAsk<cr>",
            vim.tbl_extend("force", opts, { desc = "🤖 Cody Ask" }))
        end,
      })
    end,
  },
}
