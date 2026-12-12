-- Options are automatically loaded before lazy.nvim startup.
-- LazyVim defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- Language extras selectors (must be set before plugins load)
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.lazyvim_python_ruff = "ruff"
vim.g.lazyvim_rust_diagnostics = "rust-analyzer"

local opt = vim.opt

-- Keep macOS clipboard clean: normal y/d stay in Vim's unnamed register.
-- Use <leader>y / <leader>Y to copy to system clipboard, <leader>p to paste cleanly.
opt.clipboard = ""

-- Line numbers & visual comfort
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.termguicolors = true
opt.title = true
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Indentation defaults (overridden per filetype in autocmds.lua)
opt.tabstop = 4
opt.softtabstop = 4
opt.shiftwidth = 4
opt.expandtab = true

-- Editing & search UX
opt.inccommand = "split"
opt.splitbelow = true
opt.splitright = true
opt.undofile = true
opt.swapfile = false
opt.autoread = true
opt.spell = false
opt.updatetime = 250
opt.timeoutlen = 300
opt.completeopt = { "menuone", "noselect" }
