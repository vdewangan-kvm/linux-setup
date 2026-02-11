return {
  {
    "AstroNvim/astrocore",
    opts = {
      autocmds = {
        conda_auto_detect = {
          {
            event = "VimEnter",
            callback = function()
              -- Look for environment.yml or .conda file
              local env_files = { "environment.yml", "environment.yaml", ".conda", "conda-requirements.txt" }
              
              for _, file in ipairs(env_files) do
                if vim.fn.filereadable(file) == 1 then
                  vim.notify("🐍 Found " .. file .. " - conda environment detected")
                  
                  if file:match("environment.ya?ml") then
                    -- Try to extract environment name
                    local content = vim.fn.readfile(file)
                    for _, line in ipairs(content) do
                      local env_name = line:match("name:%s*(.+)")
                      if env_name then
                        vim.notify("🐍 Suggested environment: " .. env_name)
                        break
                      end
                    end
                  end
                  break
                end
              end
            end,
          },
        },
      },
    },
  },
}

