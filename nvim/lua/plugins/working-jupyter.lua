return {
  -- Simple jupytext integration (no image dependencies)
  {
    "AstroNvim/astrocore",
    opts = {
      autocmds = {
        jupytext_integration = {
          {
            event = "BufRead",
            pattern = "*.ipynb",
            callback = function()
              local file = vim.fn.expand("%:p")
              local py_file = vim.fn.expand("%:p:r") .. ".py"

              vim.notify("🔄 Converting Jupyter notebook...")

              if vim.fn.executable("jupytext") == 1 then
                -- Set up pairing and convert
                local cmd = string.format("jupytext --set-formats ipynb,py:percent --to py:percent %s", vim.fn.shellescape(file))
                vim.fn.system(cmd)

                if vim.v.shell_error == 0 then
                  vim.cmd("edit " .. py_file)
                  vim.notify("✅ Converted to: " .. vim.fn.fnamemodify(py_file, ":t"))
                else
                  vim.notify("❌ Failed to convert notebook", vim.log.levels.ERROR)
                end
              else
                vim.notify("⚠️  Install jupytext: pip install jupytext", vim.log.levels.WARN)
              end
            end,
          },
          {
            event = "BufWritePost",
            pattern = "*.py",
            callback = function()
              local py_file = vim.fn.expand("%:p")
              local ipynb_file = vim.fn.expand("%:p:r") .. ".ipynb"

              if vim.fn.filereadable(ipynb_file) == 1 and vim.fn.executable("jupytext") == 1 then
                local cmd = string.format("jupytext --sync %s", vim.fn.shellescape(py_file))
                vim.fn.system(cmd)

                if vim.v.shell_error == 0 then
                  vim.notify("🔄 Synced with " .. vim.fn.fnamemodify(ipynb_file, ":t"))
                end
              end
            end,
          },
          {
            event = "BufRead",
            pattern = "*.py",
            callback = function()
              local py_file = vim.fn.expand("%:p")
              local ipynb_file = vim.fn.expand("%:p:r") .. ".ipynb"
              if vim.fn.filereadable(ipynb_file) == 1 then
                vim.bo.filetype = "jupyter"
                vim.notify("Jupyter filetype set for " .. vim.fn.fnamemodify(py_file, ":t"))
              end
            end,
          },
        },
      },
    },
  },

  -- Iron.nvim for Python REPL (works great with jupytext)
  {
    "hkupty/iron.nvim",
    ft = "python",
    config = function()
      require("core.keymaps").load_keymaps()
      local iron = require("iron.core")
      iron.setup({
        config = {
          scratch_repl = true,
          repl_definition = {
            python = {
              command = { "python3" },
              format = require("iron.fts.common").bracketed_paste,
            },
          },
          repl_open_cmd = require("iron.view").right(50),
        },
        highlight = {
          italic = true
        },
        ignore_blank_lines = true,
      })
    end,
  },

  -- Optional: Image support using CLI (no luarocks dependency)
  {
    "3rd/image.nvim",
    enabled = function()
      -- Only enable if ImageMagick CLI is available and we're in kitty/iterm
      return vim.fn.executable("magick") == 1 and
             (vim.env.TERM_PROGRAM == "kitty" or vim.env.TERM_PROGRAM == "iTerm.app")
    end,
    event = "VeryLazy",
    opts = {
      backend = vim.env.TERM_PROGRAM == "kitty" and "kitty" or "ueberzug",
      processor = "magick_cli", -- Use CLI, not luarocks
      integrations = {
        markdown = {
          enabled = true,
          clear_in_insert_mode = false,
          download_remote_images = true,
          only_render_image_at_cursor = false,
          filetypes = { "markdown", "vimwiki" },
        },
      },
      max_width = nil,
      max_height = nil,
      max_width_window_percentage = nil,
      max_height_window_percentage = 50,
      window_overlap_clear_enabled = false,
      editor_only_render_when_focused = false,
      hijack_file_patterns = { "*.png", "*.jpg", "*.jpeg", "*.gif", "*.webp" },
    },
  },
}