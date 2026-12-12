-- Autocmds are automatically loaded on the VeryLazy event.
-- LazyVim defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Per-language formatting & column guides
local lang_group = augroup("UserLangSettings", { clear = true })

autocmd("FileType", {
  group = lang_group,
  pattern = "go",
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.colorcolumn = "120"
  end,
})

autocmd("FileType", {
  group = lang_group,
  pattern = "python",
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.colorcolumn = "88"
    -- Visually highlight Jupyter-style # %% cell markers for iron.nvim
    vim.fn.matchadd("Title", "^# %%.*$")
  end,
})

autocmd("FileType", {
  group = lang_group,
  pattern = "rust",
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.colorcolumn = "100"
  end,
})
