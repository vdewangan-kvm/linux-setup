return {
  -- Complete Jupyter + Conda integration (self-contained)
  {
    "AstroNvim/astrocore",
    opts = {
      autocmds = {
        jupytext_conda = {
          {
            event = "BufRead",
            pattern = "*.ipynb",
            callback = function()
              local file = vim.fn.expand("%:p")
              local py_file = vim.fn.expand("%:p:r") .. ".py"

              vim.notify("🔄 Converting Jupyter notebook...")

              if vim.fn.executable("jupytext") == 1 then
                local cmd = string.format("jupytext --set-formats ipynb,py:percent --to py:percent %s", vim.fn.shellescape(file))
                vim.fn.system(cmd)

                if vim.v.shell_error == 0 then
                  vim.cmd("edit " .. py_file)
                  vim.notify("✅ Converted to: " .. vim.fn.fnamemodify(py_file, ":t"))
                else
                  vim.notify("❌ Failed to convert notebook", vim.log.levels.ERROR)
                end
              else
                vim.notify("⚠️  Install jupytext: conda install jupytext", vim.log.levels.WARN)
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
                vim.fn.system("jupytext --sync " .. vim.fn.shellescape(py_file))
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
              -- Auto-add current directory to Python path for local modules
              local project_files = { "setup.py", "pyproject.toml", "__init__.py" }
              for _, file in ipairs(project_files) do
                if vim.fn.filereadable(file) == 1 then
                  local current_dir = vim.fn.getcwd()
                  vim.env.PYTHONPATH = (vim.env.PYTHONPATH or "") .. ":" .. current_dir
                  break
                end
              end
            end,
          },
        },
      },
    },
  },

  -- Iron.nvim with simplified conda support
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
        highlight = { italic = true },
        ignore_blank_lines = true,
      })
    end,
  },
}

