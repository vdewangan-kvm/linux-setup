-- Terminal colorscheme mappings
return {
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      style = "moon",
      styles = {
        comments = { italic = true },
        keywords = { italic = true },
        functions = { italic = true },
        variables = { italic = false },
      },
    },
  },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",  -- latte, frappe, macchiato, mocha
      styles = {
        comments = { "italic" },
        keywords = { "italic" },
        functions = { "italic" },
        conditionals = { "italic" },
        types = { "italic" },
      },
      integrations = {
        gitsigns = true,
        nvimtree = true,
        telescope = true,
        treesitter = true,
      },
    },
  },
  {
    "rose-pine/neovim",
    name = "rose-pine",
    priority = 1000,
    opts = {
      variant = "main",
      styles = {
        italic = true,
        transparency = true,
      },
    },
  },
  {
    "bluz71/vim-moonfly-colors",
    name = "moonfly",
    lazy = false,
    priority = 1000,
  },
  { "ellisonleao/gruvbox.nvim" },
  {
    "navarasu/onedark.nvim",
    priority = 1000,
    opts = {
      style = 'dark',
      code_style = {
        comments = 'italic',
        keywords = 'italic',
        functions = 'italic',
        strings = 'none',
        variables = 'none'
      }
    }
  },
  {
    "craftzdog/solarized-osaka.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent = true,
      styles = {
        comments = { italic = true },
        keywords = { italic = true },
      },
    },
  },
  {
    "AstroNvim/astrocore",
    opts = {
      mappings = {
        n = {
          ["<Leader>t"] = { desc = "Terminal & Themes" },
          ["<Leader>ts"] = {
            function()
              local current_scheme = vim.fn.trim(vim.fn.execute(':colorscheme'))
              if current_scheme and current_scheme ~= "" and current_scheme ~= "default" then
                vim.notify("Current colorscheme: " .. current_scheme, vim.log.levels.INFO)
              else
                vim.notify("No custom colorscheme set.", vim.log.levels.WARN)
              end
            end,
            desc = "Show current colorscheme",
          },
          ["<Leader>tb"] = {
            function()
              if vim.o.background == "dark" then
                vim.o.background = "light"
              else
                vim.o.background = "dark"
              end
              -- Reload the current colorscheme to apply the new background
              if vim.g.colors_name then
                vim.cmd.colorscheme(vim.g.colors_name)
                vim.notify("Background set to '" .. vim.o.background .. "' for " .. vim.g.colors_name, vim.log.levels.INFO)
              else
                vim.notify("Background set to '" .. vim.o.background .. "'", vim.log.levels.INFO)
              end
            end,
            desc = "Toggle background light/dark",
          },
          ["<Leader>td"] = {
            function()
              vim.o.background = "dark"
              vim.g.tokyonight_style = "moon"
              vim.cmd.colorscheme "tokyonight"
              print "Switched to tokyonight"
            end,
            desc = "Tokyonight theme",
          },
          ["<Leader>tc"] = {
            function()
              vim.o.background = "dark"
              vim.cmd.colorscheme "catppuccin"
              print "Switched to catppuccin"
            end,
            desc = "Catppuccin theme",
          },
          ["<Leader>tr"] = {
            function()
              vim.o.background = "dark"
              vim.cmd.colorscheme "rose-pine"
              print "Switched to rose-pine"
            end,
            desc = "Rose-pine theme",
          },
          ["<Leader>tm"] = {
            function()
              vim.o.background = "dark"
              vim.cmd.colorscheme "moonfly"
              print "Switched to moonfly"
            end,
            desc = "Moonfly theme",
          },
          ["<Leader>to"] = {
            function()
              vim.o.background = "dark"
              require('onedark').load()
              vim.notify("Switched to onedark", vim.log.levels.INFO)
            end,
            desc = "Onedark theme",
          },
          ["<Leader>tg"] = {
            function()
              vim.o.background = "dark"
              vim.cmd.colorscheme "gruvbox"
              print "Switched to gruvbox"
            end,
            desc = "Gruvbox theme",
          },
          ["<Leader>tl"] = {
            function()
              vim.o.background = "light"
              vim.g.tokyonight_style = "day"
              vim.cmd.colorscheme "tokyonight"
              print "Switched to tokyonight (day)"
            end,
            desc = "Tokyonight Day theme",
          },
        },
      },
    },
  },
}

