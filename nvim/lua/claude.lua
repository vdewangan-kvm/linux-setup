-- ~/.config/nvim/lua/claude.lua
local M = {}

-- Variable to store the terminal buffer number
M.term_buf = nil

-- Helper function to find or create the Claude terminal window
local function find_or_create_claude_window()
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
  vim.fn.termopen({ "claude" })
  vim.api.nvim_buf_set_name(M.term_buf, "Claude Interactive")
end

function M.ask(prompt_lines)
  find_or_create_claude_window()

  -- Find the job ID associated with the terminal buffer
  local job_id = vim.b[M.term_buf].job_id

  if job_id then
    -- 1. Format the code with a clear instruction and join it into a single string.
    --    A blank line at the end helps ensure the final newline is processed.
    table.insert(prompt_lines, 1, "Explain this code and then return to a ready state:")
    local prompt_string = table.concat(prompt_lines, "\n") .. "\n"

    -- 2. Use nvim_paste, the reliable way to send text to a terminal.
    --    `true` means it simulates a bracketed paste, `-1` means paste at the cursor.
    vim.api.nvim_paste(prompt_string, true, -1)

  else
    vim.notify("Could not find Claude process to send text to.", vim.log.levels.ERROR)
  end
end

function M.interactive()
  find_or_create_claude_window()
end

return M
