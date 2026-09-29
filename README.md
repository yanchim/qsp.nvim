# qsp.nvim

Lightweight Quest Soft Player source support for Neovim. It uses Vim syntax rules and does not require Tree-sitter.

## Features

- Detects `.qsrc` and `.qsps` as the `qsp` filetype
- Highlights locations, labels, strings, interpolations, comments, variables, commands, functions, and numbers
- Sets QSP comment options and basic indentation for multiline `if`, `elseif`, `else`, and `act` blocks
- `:QspJump` lists locations and `$ARGS[n]` string branches for navigation

The `!` token is highlighted as a comment only at the beginning of a line or after `&`; elsewhere it can be an operator. The rules are intentionally approximate for embedded HTML and dynamic code.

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
