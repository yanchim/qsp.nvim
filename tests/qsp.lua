vim.cmd("filetype plugin indent on")
vim.cmd("syntax on")
vim.cmd("runtime plugin/qsp.lua")
vim.o.swapfile = false
vim.o.shadafile = "NONE"
vim.cmd("edit tests/example.qsrc")

assert(vim.bo.filetype == "qsp", "filetype detection failed")
assert(vim.bo.commentstring == "!! %s", "commentstring was not set")
assert(vim.bo.indentexpr == "GetQspIndent(v:lnum)", "indent expression was not set")

local function syntax_at(line, pattern)
  local text = vim.fn.getline(line)
  local column = assert(string.find(text, pattern, 1, true), "missing token: " .. pattern)
  return vim.fn.synIDattr(vim.fn.synID(line, column, true), "name")
end

assert(syntax_at(1, "# example") == "qspLocation", "location highlight failed")
assert(syntax_at(2, "! 0") ~= "qspComment", "inequality was highlighted as a comment")
assert(syntax_at(3, "<<") == "qspInterpolation", "interpolation highlight failed")
assert(syntax_at(3, "$name") == "qspVariable", "variable highlight failed")
assert(syntax_at(7, "!! note") == "qspComment", "comment highlight failed")

local navigation = require("qsp.navigation")
local entries = navigation.entries(0)
assert(entries[1].label == "Location: example", "location navigation failed")
vim.fn.append(8, { "if $ARGS[1] = 'staytoend':", "elseif $args[2] = \"good\":", "if ARGS[3] = 1:" })
entries = navigation.entries(0)
assert(entries[2].label == "Arguments: $ARGS[1] = 'staytoend'", "argument navigation failed")
assert(entries[3].label == 'Arguments: $ARGS[2] = "good"', "second argument navigation failed")
assert(#entries == 3, "numeric checks should not be navigation entries")

local previous_select = vim.ui.select
vim.ui.select = function(items, _, callback)
  callback(items[2])
end
vim.cmd("QspJump")
assert(vim.api.nvim_win_get_cursor(0)[1] == 9, "jump command failed")
vim.ui.select = previous_select

vim.bo.shiftwidth = 4
vim.cmd("normal! gg=G")
assert(vim.fn.indent(3) == 4, "block indentation failed")
assert(vim.fn.indent(4) == 0, "else indentation failed")
assert(vim.fn.indent(6) == 0, "end indentation failed")

vim.fn.append(8, { "if x:", "  #Compact", "  --- Compact" })
vim.cmd("normal! gg=G")
assert(syntax_at(10, "#Compact") == "qspLocation", "compact location highlight failed")
assert(vim.fn.indent(10) == 0, "location indentation failed")
assert(vim.fn.indent(11) == 0, "location end indentation failed")

vim.cmd("edit! tests/example.qsps")
assert(vim.bo.filetype == "qsp", ".qsps filetype detection failed")
local dir = vim.fn.tempname()
vim.fn.mkdir(dir .. "/src", "p")
vim.fn.writefile({}, dir .. "/test.qproj")
vim.fn.writefile({ "#caller", "act 'Go': GT 'hall', 'enter' & gs 'hall', 'missing'", "!! gt 'hall'" }, dir .. "/caller.qsrc")
vim.fn.writefile({ "# other", "if $args[0] = 'enter':", "# Hall", "if $args[1] = 'enter':",
  "elseif $args[0] = 'enter':", "--- Hall ---" }, dir .. "/src/different name.qsps")
vim.cmd("edit " .. vim.fn.fnameescape(dir .. "/caller.qsrc"))
local caller = vim.api.nvim_get_current_buf()
local jump = vim.api.nvim_replace_termcodes("<C-]>", true, false, true)
local back = vim.api.nvim_replace_termcodes("<C-t>", true, false, true)
for _, target in ipairs({ { 17, 5 }, { 44, 3 } }) do
  vim.api.nvim_win_set_cursor(0, { 2, target[1] })
  vim.cmd("normal! " .. jump)
  assert(vim.fn.expand("%:t") == "different name.qsps" and vim.fn.line(".") == target[2])
  vim.cmd("normal! " .. back)
  assert(vim.api.nvim_get_current_buf() == caller)
end
vim.api.nvim_win_set_cursor(0, { 3, 8 })
assert(require("qsp.definition").tags("hall", "c") == vim.NIL)
vim.cmd("enew!")
vim.bo.filetype = "qsp"
vim.api.nvim_buf_set_lines(0, 0, -1, false, {
  "# First", "--- First ---", "# Baker's Hall", [[if $ARGS[0] = "it's ready":]],
  "elseif $args[2] = 'she''s here': *pl 'yes'", "if $args[0] = '<<dynamic>>':",
  "--- Baker's Hall ---", "if $args[0] = 'outside':",
})
local clipboard = {}
vim.g.clipboard = {
  name = "test clipboard",
  copy = { ["+"] = function(lines) clipboard = lines end, ["*"] = function() end },
  paste = { ["+"] = function() return { clipboard, "v" } end, ["*"] = function() return { {}, "v" } end },
  cache_enabled = 0,
}
vim.api.nvim_win_set_cursor(0, { 4, 8 })
local mapped = vim.fn.maparg("<LocalLeader>y", "n", false, true)
assert(mapped.buffer == 1 and mapped.rhs:find("QspCopyCall", 1, true))
vim.cmd("QspCopyCall")
assert(clipboard[1] == "gt 'Baker''s Hall', 'it''s ready'")
assert(vim.fn.getreg('"') == clipboard[1])
vim.api.nvim_win_set_cursor(0, { 5, 8 })
local original_input = vim.fn.input
local inputs = { "42", "'kitchen'" }
vim.fn.input = function() return table.remove(inputs, 1) end
vim.cmd("QspCopyCall")
vim.fn.input = original_input
assert(#inputs == 0 and clipboard[1] == "gt 'Baker''s Hall', 42, 'kitchen', 'she''s here'")
for _, row in ipairs({ 6, 8 }) do
  vim.api.nvim_win_set_cursor(0, { row, 10 })
  vim.cmd("QspCopyCall")
  assert(clipboard[1] == "gt 'Baker''s Hall', 42, 'kitchen', 'she''s here'")
end
vim.bo.filetype = "text"
assert(vim.fn.exists(":QspCopyCall") == 0)
assert(vim.fn.maparg("<LocalLeader>y", "n") == "")
vim.fn.delete(dir, "rf")
print("qsp.nvim checks passed")
vim.cmd("qa!")
