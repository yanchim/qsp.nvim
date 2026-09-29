local M = {}

local function argument_branch(line)
  local keyword, index, value = line:match("^%s*(%a+)%s+%$[Aa][Rr][Gg][Ss]%s*%[%s*(%d+)%s*%]%s*=%s*(.+)$")
  if not keyword or (keyword:lower() ~= "if" and keyword:lower() ~= "elseif") then
    return nil
  end

  local quote = value:sub(1, 1)
  if quote ~= "'" and quote ~= '"' then
    return nil
  end

  local cursor = 2
  while cursor <= #value do
    if value:sub(cursor, cursor) == quote then
      if value:sub(cursor + 1, cursor + 1) == quote then
        cursor = cursor + 2
      elseif value:sub(cursor + 1):match("^%s*:") then
        return "$ARGS[" .. index .. "] = " .. value:sub(1, cursor)
      else
        return nil
      end
    else
      cursor = cursor + 1
    end
  end

  return nil
end

function M.entries(bufnr)
  bufnr = bufnr and bufnr ~= 0 and bufnr or vim.api.nvim_get_current_buf()
  local entries = {}
  for line_number, line in ipairs(vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)) do
    local location = line:match("^#%s*(.-)%s*$")
    if location and location ~= "" then
      entries[#entries + 1] = { label = "Location: " .. location, line = line_number, bufnr = bufnr }
    else
      local branch = argument_branch(line)
      if branch then
        entries[#entries + 1] = { label = "Arguments: " .. branch, line = line_number, bufnr = bufnr }
      end
    end
  end
  return entries
end

function M.select()
  local bufnr = vim.api.nvim_get_current_buf()
  if vim.bo[bufnr].filetype ~= "qsp" then
    vim.notify("QspJump is available in QSP files", vim.log.levels.WARN)
    return
  end

  local entries = M.entries(bufnr)
  vim.ui.select(entries, {
    prompt = "QSP location or argument branch",
    format_item = function(entry)
      return entry.label
    end,
  }, function(entry)
    if entry and vim.api.nvim_buf_is_valid(entry.bufnr) then
      vim.api.nvim_set_current_buf(entry.bufnr)
      vim.api.nvim_win_set_cursor(0, { entry.line, 0 })
    end
  end)
end

return M
