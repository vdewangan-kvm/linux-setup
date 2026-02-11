-- ~/.config/nvim/lua/plugins/claude.lua
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = {
    mappings = {
      n = {
        ["<leader>Ca"] = {
          function()
            local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
            require("claude").ask(lines)
          end,
          desc = "Claude: Ask about file",
        },
        ["<leader>Ci"] = {
          function() require("claude").interactive() end,
          desc = "Claude: Interactive chat",
        },
      },
      v = {
        ["<leader>Ca"] = {
          function()
            local start_line = vim.fn.getpos("'<")[2]
            local end_line = vim.fn.getpos("'>")[2]
            local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)
            require("claude").ask(lines)
          end,
          desc = "Claude: Ask about selection",
        },
      },
    },
  },
}
