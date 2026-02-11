-- ~/.config/nvim/lua/user/gemini.lua
local M = {}

-- Variable to store the terminal buffer number
M.term_buf = nil

-- Helper function to find or create the Gemini terminal window
local function find_or_create_gemini_window()
  -- If we have a buffer number and it still exists, try to find the window
  if M.term_buf and vim.api.nvim_buf_is_valid(M.term_buf) then
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_win_get_buf(win) == M.term_buf then
        vim.api.nvim_set_current_win(win) -- Window found, focus it
        return
      end
    end
  end

  -- If no window was found, create a new one
  vim.cmd('botright vnew')
  M.term_buf = vim.api.nvim_get_current_buf() -- Store the new buffer number
  vim.fn.termopen({ "gemini", "-i" })
  vim.api.nvim_buf_set_name(M.term_buf, "Gemini Interactive")
end

function M.ask(prompt_lines)
  find_or_create_gemini_window()

  -- Find the job ID associated with the terminal buffer
  local job_id = vim.b[M.term_buf].job_id

  if job_id then
    -- 1. Format the code with a clear instruction and join it into a single string.
    --    A blank line at the end helps ensure the final newline is processed.
    table.insert(prompt_lines, 1, "Explain this code and then return to a ready state:")
    local prompt_string = table.concat(prompt_lines, "\n") .. "\n"

    -- 2. Use nvim_paste, the reliable way to send text to a terminal.
    --    `true` means it simulates a bracketed paste, ` -1` means paste at the cursor.
    vim.api.nvim_paste(prompt_string, true, -1)

  else
    vim.notify("Could not find Gemini process to send text to.", vim.log.levels.ERROR)
  end
end

function M.interactive()
  find_or_create_gemini_window()
end

return M

-- -- ~/.config/nvim/lua/user/gemini.lua
-- local M = {}
--
-- -- Variable to store the terminal buffer number
-- M.term_buf = nil
--
-- -- Helper function to find or create the Gemini terminal window
-- local function find_or_create_gemini_window()
--   -- If we have a buffer number and it still exists, try to find the window
--   if M.term_buf and vim.api.nvim_buf_is_valid(M.term_buf) then
--     for _, win in ipairs(vim.api.nvim_list_wins()) do
--       if vim.api.nvim_win_get_buf(win) == M.term_buf then
--         vim.api.nvim_set_current_win(win) -- Window found, focus it
--         return
--       end
--     end
--   end
--
--   -- If no window was found, create a new one
--   vim.cmd('botright vnew')
--   M.term_buf = vim.api.nvim_get_current_buf() -- Store the new buffer number
--   vim.fn.termopen({ "gemini", "-i" })
--   vim.api.nvim_buf_set_name(M.term_buf, "Gemini Interactive")
-- end
--
-- function M.ask(prompt_lines)
--   find_or_create_gemini_window()
--
--   -- Find the job ID associated with the terminal buffer
--   local job_id = vim.b[M.term_buf].job_id
--
--   if job_id then
--     -- Add newlines to ensure the prompt is sent as a distinct block
--     local formatted_prompt = table.concat(prompt_lines, "\n") .. "\n"
--     vim.fn.chansend(job_id, formatted_prompt)
--   else
--     vim.notify("Could not find Gemini process to send text to.", vim.log.levels.ERROR)
--   end
-- end
--
-- function M.interactive()
--   find_or_create_gemini_window()
-- end
--
-- return M
-- ~/.config/nvim/lua/user/gemini.lua
-- local M = {}
--
-- function M.ask(prompt_lines)
--   -- 1. Create a new vertical split for the output.
--   vim.cmd('botright vnew')
--   vim.api.nvim_buf_set_name(0, "Gemini Response") -- Set buffer name
--   vim.bo.filetype = "markdown"
--
--   -- Get the new buffer handle for writing the output
--   local buf = vim.api.nvim_get_current_buf()
--
--   -- 2. Run gemini-cli asynchronously, piping the content.
--   vim.fn.jobstart({ "gemini" }, {
--     stdin = "pipe",
--     stdout = vim.schedule_wrap(function(_, data)
--       if data then
--         vim.api.nvim_buf_set_lines(buf, -1, -1, false, vim.split(data, "\n"))
--       end
--     end),
--     on_exit = vim.schedule_wrap(function()
--       vim.api.nvim_buf_set_option(buf, "modifiable", false) -- Make buffer read-only on exit
--     end),
--     on_stderr = vim.schedule_wrap(function(_, data)
--       if data then
--         vim.api.nvim_buf_set_lines(buf, -1, -1, false, { "ERROR:", data })
--       end
--     end),
--     on_stdin = function(job_id)
--       -- 3. This is where we send the context (your file/selection)
--       vim.fn.chansend(job_id, prompt_lines)
--       vim.fn.chanclose(job_id, "stdin")
--     end,
--   })
-- end
--
-- function M.interactive()
--   -- Create a new vertical split.
--   vim.cmd('botright vnew')
--   -- Start the terminal process in the new active window.
--   vim.fn.termopen({ "gemini", "-i" })
-- end
--
-- return M
-- -- ~/.config/nvim/lua/user/gemini.lua
-- local M = {}
--
-- function M.ask(prompt_lines)
--   -- 1. Create a floating window for the output
--   local width = math.floor(vim.o.columns * 0.8)
--   local height = math.floor(vim.o.lines * 0.8)
--   local row = math.floor((vim.o.lines - height) / 2)
--   local col = math.floor((vim.o.columns - width) / 2)
--
--   local buf = vim.api.nvim_create_buf(false, true) -- Create a scratch buffer
--   vim.api.nvim_open_win(buf, true, {
--     relative = "editor",
--     width = width,
--     height = height,
--     row = row,
--     col = col,
--     style = "minimal",
--     border = "rounded",
--   })
--
--   -- Set buffer options for a clean output window
--   vim.bo[buf].filetype = "markdown"
--   vim.bo[buf].buftype = "nofile"
--   vim.bo[buf].bufhidden = "hide"
--   vim.bo[buf].swapfile = false
--   vim.api.nvim_buf_set_name(buf, "Gemini Response")
--
--   -- 2. Run gemini-cli asynchronously
--   vim.fn.jobstart({ "gemini" }, {
--     stdin = "pipe",
--     stdout = vim.schedule_wrap(function(_, data)
--       if data then
--         vim.api.nvim_buf_set_lines(buf, -1, -1, false, vim.split(data, "\n"))
--       end
--     end),
--     on_exit = vim.schedule_wrap(function()
--       vim.api.nvim_buf_set_option(buf, "modifiable", false) -- Make buffer read-only on exit
--     end),
--     on_stderr = vim.schedule_wrap(function(_, data)
--       if data then
--         vim.api.nvim_buf_set_lines(buf, -1, -1, false, { "ERROR:", data })
--       end
--     end),
--     on_stdin = function(job_id)
--       -- 3. Pipe the prompt lines to the process's stdin
--       vim.fn.chansend(job_id, prompt_lines)
--       vim.fn.chanclose(job_id, "stdin")
--     end,
--   })
-- end
--
--
-- -- function M.interactive()
-- --   -- Create a buffer for the terminal
-- --   local buf = vim.api.nvim_create_buf(false, true)
-- --
-- --   -- Create a floating window for the buffer
-- --   local width = math.floor(vim.o.columns * 0.8)
-- --   local height = math.floor(vim.o.lines * 0.8)
-- --   local row = math.floor((vim.o.lines - height) / 2)
-- --   local col = math.floor((vim.o.columns - width) / 2)
-- --   local win = vim.api.nvim_open_win(buf, true, {
-- --     relative = "editor",
-- --     width = width,
-- --     height = height,
-- --     row = row,
-- --     col = col,
-- --     style = "minimal",
-- --     border = "rounded",
-- --   })
-- --
-- --   -- Start the terminal process inside the new window
-- --   -- We pass the command as a table {'gemini', '-i'} to avoid any shell parsing issues.
-- --   vim.fn.termopen({ "gemini", "-i" })
-- --
-- --   -- Optional: Set window-specific options
-- --   vim.api.nvim_set_option_value("winhl", "Normal:Normal,NormalFloat:NormalFloat", { win = win })
-- -- end
--
-- function M.interactive()
--   -- 1. Create a new vertical split.
--   --    'botright' places it on the far right, and 'vnew' creates it.
--   vim.cmd('botright vnew')
--
--   -- 2. Start the terminal process in the new active window.
--   --    We pass the command as a table to avoid shell parsing issues.
--   vim.fn.termopen({ "gemini", "-i" })
-- end
--
-- return M
