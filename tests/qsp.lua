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
print("qsp.nvim checks passed")
vim.cmd("qa!")
