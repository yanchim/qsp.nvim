# qsp.nvim

Lightweight Quest Soft Player source support for Neovim. It uses Vim syntax rules and does not require Tree-sitter.

## Features

- Detects `.qsrc` and `.qsps` as the `qsp` filetype
- Highlights locations, labels, strings, interpolations, comments, variables, commands, functions, and numbers
- Sets QSP comment options and basic indentation for multiline `if`, `elseif`, `else`, and `act` blocks
- `:QspJump` lists locations and `$ARGS[n]` string branches for navigation
- On a line such as `if $ARGS[0] = 'start':` inside `# mirror`, press `<LocalLeader>y` (normally `\y`) or run `:QspCopyCall` to copy `gt 'mirror', 'start'` for the player console. For `$ARGS[1]` and above, it prompts for each preceding QSP expression. The call goes to the unnamed register and, when available, the system clipboard.
- On a literal `GT`, `GOTO`, `XGT`, `XGOTO`, `GS`, or `GOSUB` call, use `CTRL-]` to follow the definition, `g]` to choose among matches, and `CTRL-T` to return.

The `!` token is highlighted as a comment only at the beginning of a line or after `&`; elsewhere it can be an operator. The rules are intentionally approximate for embedded HTML and dynamic code.

For example, `gt 'mirror', 'start'` targets the matching `$ARGS[0]` string branch in `# mirror`. If the branch is missing, the jump lands on the location header. The search follows location declarations across source files under the nearest QSP project or Git root, with the current directory as a fallback. The lookup handles direct, single-line calls with a literal location name.

## Install

Clone this repository:

```sh
git clone https://github.com/yanchim/qsp.nvim.git ~/repos/qsp.nvim
```

Add this before opening a QSP source file in `init.lua`:

```lua
vim.opt.runtimepath:prepend(vim.fn.expand("~/repos/qsp.nvim"))
```

Or install the checkout with your Neovim plugin manager. No setup call is needed.

## Test

From this repository:

```sh
nvim --headless -u NONE -i NONE -n --cmd 'set rtp^=.' -c 'lua dofile("tests/qsp.lua")'
```

The syntax groups are informed by the Girl Life project's VS Code QSP grammar.
