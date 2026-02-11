return {
  -- Jupyter + Conda integration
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
                  
                  -- Auto-detect and set conda environment
                  local conda_env = vim.fn.system("conda info --json | jq -r '.active_prefix_name // \"base\"'"):gsub("\n", "")
                  if conda_env and conda_env ~= "" then
                    vim.notify("🐍 Using conda env: " .. conda_env)
                  end
                else
                  vim.notify("❌ Failed to convert notebook", vim.log.levels.ERROR)
                end
              else
                vim.notify("⚠️  Install jupytext in conda: conda install jupytext", vim.log.levels.WARN)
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
        },
      },
    },
  },
  
  -- Iron.nvim with conda support
  {
    "hkupty/iron.nvim",
    ft = "python",
    config = function()
      require("core.keymaps").load_keymaps()
      local iron = require("iron.core")
      
      -- Function to get conda python path
      local function get_conda_python(env_name)
        if env_name and env_name ~= "" then
          local cmd = string.format("conda run -n %s which python", env_name)
          local python_path = vim.fn.system(cmd):gsub("\n", "")
          return python_path
        else
          return "python3"
        end
      end
      
      iron.setup({
        config = {
          scratch_repl = true,
          repl_definition = {
            python = {
              command = function()
                -- Use current conda environment
                local current_env = vim.fn.system("conda info --json | jq -r '.active_prefix_name // \"base\"'"):gsub("\n", "")
                local python_path = get_conda_python(current_env)
                return { python_path }
              end,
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