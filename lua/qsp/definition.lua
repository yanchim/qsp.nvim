local M = {}
local commands = { gt = true, ["goto"] = true, xgt = true, xgoto = true, gs = true, gosub = true }

local function literal(line, start)
  local quote = line:sub(start, start)
  if quote ~= "'" and quote ~= '"' then
    return
  end
  local i = start + 1
  while i <= #line do
    i = line:find(quote, i, true)
    if not i then
      return
    end
    if line:sub(i + 1, i + 1) ~= quote then
      return line:sub(start + 1, i - 1):gsub(quote .. quote, quote), i
    end
    i = i + 2
  end
end

local function call_at_cursor(line, column)
  local i, statement = 1, true
  while i <= #line do
    local char = line:sub(i, i)
    if char == "'" or char == '"' then
      local _, finish = literal(line, i)
      i, statement = (finish or #line) + 1, false
    elseif char == "!" and statement then
      return
    elseif char:match("%s") then
      i = i + 1
    elseif char == ":" or char == "&" then
      i, statement = i + 1, true
    else
      local word, start = line:sub(i):match("^(%a+)%s*%(?%s*()")
      if statement and word and commands[word:lower()] then
        start = i + start - 1
        local name, finish = literal(line, start)
        if name and not name:find("<<", 1, true) then
          local rest = line:sub(finish + 1):match("^%s*(.*)")
          if rest == "" or rest:match("^[,&)]") then
            local argstart = line:sub(finish + 1):match("^%s*,%s*()")
            local argument
            if argstart then
              local value, last = literal(line, finish + argstart)
              if last then
                finish = last
                local tail = line:sub(last + 1):match("^%s*(.*)")
                if (tail == "" or tail:match("^[,&)]")) and not value:find("<<", 1, true) then
                  argument = value
                end
              end
            end
            if column >= i and column <= finish then
              for _, id in ipairs(vim.fn.synstack(vim.fn.line("."), i)) do
                local group = vim.fn.synIDattr(id, "name")
                if group:match("^qsp.*String$") or group == "qspComment" then
                  return
                end
              end
              return name, argument
            end
          end
        end
      end
      i, statement = i + (word and #word or 1), false
    end
  end
end

local function project_root(directory)
  local dir = directory
  while true do
    if
      vim.fn.getftype(dir .. "/.git") ~= "" or #vim.fn.globpath(dir, "*.qproj", true, true) > 0
    then
      return dir
    end
    local parent = vim.fn.fnamemodify(dir, ":h")
    if dir == parent then
      return directory
    end
    dir = parent
  end
end

local function source_files(root, name)
  local files = {}
  if vim.system and vim.fn.executable("rg") == 1 then
    local pattern = "^#[ \\t]*" .. vim.fn.escape(name, [[\.^$|?*+()[]{}]]) .. "[ \\t]*\\r?$"
    local found = vim
      .system(
        {
          "rg",
          "--no-config",
          "-0li",
          "--iglob",
          "*.qsrc",
          "--iglob",
          "*.qsps",
          "-e",
          pattern,
          ".",
        },
        { cwd = root }
      )
      :wait()
    if found.code > 1 then
      error("QSP source search failed: " .. found.stderr)
    end
    for path in found.stdout:gmatch("[^%z]+") do
      files[root .. "/" .. path:sub(3)] = true
    end
  else
    for _, ext in ipairs({ "qsrc", "qsps" }) do
      for _, path in ipairs(vim.fn.globpath(root, "**/*." .. ext, true, true)) do
        files[path] = true
      end
    end
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    local path = vim.api.nvim_buf_get_name(buf)
    if
      vim.api.nvim_buf_is_loaded(buf)
      and vim.startswith(path, root .. "/")
      and (path:lower():match("%.qsrc$") or path:lower():match("%.qsps$"))
    then
      files[path] = buf
    end
  end
  return files
end

function M.tags(_, flags)
  if not flags:find("c", 1, true) then
    return vim.NIL
  end
  local name, argument = call_at_cursor(vim.api.nvim_get_current_line(), vim.fn.col("."))
  if not name then
    return vim.NIL
  end
  local root = project_root(vim.fn.expand("%:p:h"))
  local files = source_files(root, name)
  local tags = {}
  local branch = require("qsp.navigation").argument_branch
  for _, file in ipairs(vim.fn.sort(vim.tbl_keys(files))) do
    local buf = files[file]
    local lines = buf == true and vim.fn.readfile(file)
      or vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    local header, matched
    local function add(line)
      tags[#tags + 1] = { name = name, filename = file, cmd = tostring(line) }
    end
    for i, line in ipairs(lines) do
      if i == 1 then
        line = line:gsub("^\239\187\191", "")
      end
      local location = line:match("^#%s*(.-)%s*$")
      if location or line:match("^%-%-%-") then
        if header and not matched then
          add(header)
        end
        header = location and vim.fn.tolower(location) == vim.fn.tolower(name) and i or nil
        matched = false
      elseif header and argument then
        local _, index, value = branch(line)
        if index == 0 and value == argument then
          add(i)
          matched = true
        end
      end
    end
    if header and not matched then
      add(header)
    end
  end
  return tags
end

return M
