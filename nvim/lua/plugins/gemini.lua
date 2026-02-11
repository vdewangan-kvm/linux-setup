-- ~/.config/nvim/lua/plugins/gemini.lua
-- ~/.config/nvim/lua/plugins/gemini.lua
-- ~/.config/nvim/lua/user/plugins/gemini.lua
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    mappings = {
      n = {
        ["<leader>ga"] = {
          function()
            local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
            require("gemini").ask(lines)
          end,
          desc = "Gemini: Ask about file",
        },
        -- ADD THIS NEW KEYMAP
        ["<leader>gi"] = {
          function()
            require("gemini").interactive()
          end,
          desc = "Gemini: Interactive chat",
        },
      },
      v = {
        ["<leader>ga"] = {
          function()
            local start_line = vim.fn.getpos("'<")[2]
            local end_line = vim.fn.getpos("'>")[2]
            local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
            require("gemini").ask(lines)
          end,
          desc = "Gemini: Ask about selection",
        },
      },
    },
  },
}
