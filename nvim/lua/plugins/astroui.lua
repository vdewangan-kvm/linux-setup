-- if true then return {} end -- WARN: REMOVE THIS LINE TO ACTIVATE THIS FILE

-- AstroUI provides the basis for configuring the AstroNvim User Interface
-- Configuration documentation can be found with `:h astroui`
-- NOTE: We highly recommend setting up the Lua Language Server (`:LspInstall lua_ls`)
--       as this provides autocomplete and documentation while editing

---@type LazySpec
return {
  "AstroNvim/astroui",
  ---@type AstroUIOpts
  opts = {
    -- change colorscheme
    colorscheme = "catppuccin-mocha",
    -- AstroUI allows you to easily modify highlight groups easily for any and all colorschemes
    highlights = {
      init = function()
        -- Enable terminal italic support
        vim.opt.termguicolors = true

        -- Function to apply italics
        local function apply_italics()
          local groups = {
            -- Comments
            "Comment",
            "@comment",
            "@comment.documentation",
            -- Keywords
            "@keyword",
            "@keyword.function",
            "@keyword.return",
            "@keyword.operator",
            -- Functions and Methods
            "@function",
            "@function.call",
            "@function.builtin",
            "@function.method",
            "@method",
            "@method.call",
          }

          for _, group in ipairs(groups) do
            local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
            if hl and next(hl) ~= nil then
              hl.italic = true
              vim.api.nvim_set_hl(0, group, hl)
            end
          end
        end

        -- Apply italics on initial load
        vim.defer_fn(apply_italics, 100)

        -- Apply italic styling when colorscheme changes
        vim.api.nvim_create_autocmd("ColorScheme", {
          callback = function()
            vim.defer_fn(apply_italics, 100)
          end,
        })

        return {}
      end,
      astrodark = { -- a table of overrides/changes when applying the astrotheme theme
        -- Normal = { bg = "#000000" },
      },
    },
    -- Icons can be configured throughout the interface
    icons = {
      -- configure the loading of the lsp in the status line
      LSPLoading1 = "⠋",
      LSPLoading2 = "⠙",
      LSPLoading3 = "⠹",
      LSPLoading4 = "⠸",
      LSPLoading5 = "⠼",
      LSPLoading6 = "⠴",
      LSPLoading7 = "⠦",
      LSPLoading8 = "⠧",
      LSPLoading9 = "⠇",
      LSPLoading10 = "⠏",
    },
  },
}
