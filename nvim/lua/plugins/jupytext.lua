return {
  {
    "goerz/jupytext.vim",
    ft = { "python", "jupyter" },
    config = function()
      -- Plugin-specific autocmds
      local augroup = vim.api.nvim_create_augroup("JupytextPlugin", { clear = true })
      
      vim.api.nvim_create_autocmd("BufNewFile", {
        group = augroup,
        pattern = "*.ipynb",
        callback = function()
          vim.bo.filetype = "python"
        end,
      })
      
      vim.api.nvim_create_autocmd("BufRead", {
        group = augroup,
        pattern = "*.ipynb",
        callback = function()
          vim.cmd("Jupytext")
        end,
      })
    end,
  }
}

-- return {
--   {
--     "AstroNvim/astrocore",
--     opts = {
--       autocmds = {
--         jupytext = {
--           {
--             event = "BufRead",
--             pattern = "*.ipynb",
--             callback = function()
--               local file = vim.fn.expand("%:p")
--               local py_file = vim.fn.expand("%:p:r") .. ".py"
--               
--               if vim.fn.executable("jupytext") == 1 then
--                 vim.fn.system("jupytext --to py:percent " .. vim.fn.shellescape(file))
--                 vim.cmd("edit " .. py_file)
--                 vim.notify("Converted notebook to Python")
--               else
--                 vim.notify("jupytext not found", vim.log.levels.WARN)
--               end
--             end,
--           },
--         },
--       },
--     },
--   },
-- }
--
