-- This file is for additional configuration and settings that should be loaded after all plugins have been set up.
-- For example, you can use this file to set options, create commands, or define autocmds.
--
-- This file is automatically loaded by the AstroNvim framework. To disable it, just remove the file.
--
-- You can add your own configuration here.
return {
  plugins = {
    {
      "akinsho/toggleterm.nvim",
      opts = {
        -- open_mapping = [[<c-t>]],
        -- direction = "float",
        -- insert_mappings = false,
        -- terminal_mappings = false,
        -- start_in_insert = false,
        -- close_on_exit = true,
        -- float_opts = {
        --   border = "curved",
        -- },
        -- winbar = {
        --   enabled = true,
        --   name_formatter = function(term)
        --     return term.name
        --   end,
        -- },
      },
      config = function(_, opts)
        local Terminal = require("toggleterm.terminal").Terminal
        local lazygit = Terminal:new {
          cmd = "lazygit",
          dir = vim.fn.getcwd(),
          direction = "float",
          float_opts = {
            border = "double",
          },
          -- function to run on opening the terminal
          on_open = function(term)
            vim.cmd "startinsert!"
            vim.api.nvim_buf_set_keymap(term.bufnr, "n", "q", "<cmd>close<CR>", { noremap = true, silent = true })
          end,
          -- function to run on closing the terminal
          on_close = function(_)
            vim.cmd "startinsert!"
          end,
        }

        function _LAZYGIT_TOGGLE()
          lazygit:toggle()
        end

        local node = Terminal:new { cmd = "node", hidden = true }

        function _NODE_TOGGLE()
          node:toggle()
        end

        local ncdu = Terminal:new { cmd = "ncdu", hidden = true }

        function _NCDU_TOGGLE()
          ncdu:toggle()
        end

        local htop = Terminal:new { cmd = "htop", hidden = true }

        function _HTOP_TOGGLE()
          htop:toggle()
        end

        local python = Terminal:new { cmd = "python", hidden = true }

        function _PYTHON_TOGGLE()
          python:toggle()
        end

        local ipython = Terminal:new { cmd = "ipython", hidden = true }
        function _IPYTHON_TOGGLE()
          ipython:toggle()
        end

        require("toggleterm").setup(opts)

        local keymap = vim.keymap
        keymap.set("n", "<leader>lg", "<cmd>lua _LAZYGIT_TOGGLE()<cr>", { desc = "Git" })
        keymap.set("n", "<leader>tn", "<cmd>lua _NODE_TOGGLE()<cr>", { desc = "Node" })
        keymap.set("n", "<leader>tu", "<cmd>lua _NCDU_TOGGLE()<cr>", { desc = "Disk Usage" })
        keymap.set("n", "<leader>tt", "<cmd>lua _HTOP_TOGGLE()<cr>", { desc = "Htop" })
        keymap.set("n", "<leader>tp", "<cmd>lua _PYTHON_TOGGLE()<cr>", { desc = "Python" })
        keymap.set("n", "<leader>ti", "<cmd>lua _IPYTHON_TOGGLE()<cr>", { desc = "IPython" })
      end,
    },
  },
}
