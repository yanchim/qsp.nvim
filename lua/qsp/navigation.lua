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
        return "$ARGS[" .. index .. "] = " .. value:sub(1, cursor), tonumber(index),
          (value:sub(2, cursor - 1):gsub(quote .. quote, quote))
      else
        return nil
      end
    else
      cursor = cursor + 1
    end
  end

  return nil
end

M.argument_branch = argument_branch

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

local function quote(value)
  return "'" .. value:gsub("'", "''") .. "'"
end

function M.copy_call()
  local line = vim.api.nvim_get_current_line()
  local _, index, value = argument_branch(line)
  if not index or value:find("<<", 1, true) then
    vim.notify("Place the cursor on an if or elseif comparing $ARGS[n] to a literal string", vim.log.levels.WARN)
    return
  end

  local boundary = vim.fn.search([[^\%(#\|---\)]], "bnW")
  local location = boundary > 0 and vim.fn.getline(boundary):match("^#%s*(.-)%s*$")
  if not location or location == "" or location:find("<<", 1, true) then
    vim.notify("No enclosing QSP location with a literal name", vim.log.levels.WARN)
    return
  end

  local args = { quote(location) }
  for position = 0, index - 1 do
    local expr = vim.trim(vim.fn.input(("QSP expression for ARGS[%d]: "):format(position), "''"))
    if expr == "" then
      return
    end
    args[#args + 1] = expr
  end
  args[#args + 1] = quote(value)
  local call = "gt " .. table.concat(args, ", ")
  vim.fn.setreg('"', call, "v")
  if vim.fn.has("clipboard") == 1 then
    vim.fn.setreg("+", call, "v")
    vim.notify("Copied " .. call)
  else
    vim.notify("Copied to the unnamed register: " .. call)
  end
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
