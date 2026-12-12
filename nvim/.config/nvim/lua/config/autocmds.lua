-- =============================================================================
-- lua/config/autocmds.lua — Autocommands and Go / Rust / Python filetype tuning
-- =============================================================================

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Highlight on Yank
augroup("YankHighlight", { clear = true })
autocmd("TextYankPost", {
  group = "YankHighlight",
  callback = function()
    vim.highlight.on_yank({ higroup = "IncSearch", timeout = 150 })
  end,
})

-- Go settings (real tabs, 120 col guide, :make -> go test)
augroup("GoSettings", { clear = true })
autocmd("FileType", {
  group = "GoSettings",
  pattern = "go",
  callback = function()
    vim.opt_local.expandtab = false
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.colorcolumn = "120"
    vim.opt_local.makeprg = "go test ./..."
    vim.keymap.set("n", "<leader>m", "<cmd>make<CR>", {
      buffer = true,
      desc = "Run go test (:make -> quickfix)",
    })
  end,
})

-- Rust settings (4 spaces, 100 col guide, :make -> cargo check)
augroup("RustSettings", { clear = true })
autocmd("FileType", {
  group = "RustSettings",
  pattern = "rust",
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.colorcolumn = "100"
    vim.opt_local.makeprg = "cargo check"
    vim.keymap.set("n", "<leader>m", "<cmd>make<CR>", {
      buffer = true,
      desc = "Run cargo check (:make -> quickfix)",
    })
  end,
})

-- Python settings (4 spaces, 88 col guide, traceback errorformat, # %% highlight)
augroup("PythonSettings", { clear = true })
autocmd("FileType", {
  group = "PythonSettings",
  pattern = "python",
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.colorcolumn = "88"
    vim.fn.matchadd("Title", "^# %%.*$")

    vim.opt_local.makeprg = "python %"
    vim.opt_local.errorformat = table.concat({
      '%A  File "%f"\\, line %l\\, in %o',
      '%A  File "%f"\\, line %l',
      "%C    %.%#",
      "%Z%[%^ ]%\\@=%m",
      "%-G%.%#",
    }, ",")

    vim.keymap.set("n", "<leader>m", "<cmd>make<CR>", {
      buffer = true,
      desc = "Run Python file (:make -> quickfix)",
    })
  end,
})

-- Trim trailing whitespace on save
augroup("TrimWhitespace", { clear = true })
autocmd("BufWritePre", {
  group = "TrimWhitespace",
  pattern = { "*.py", "*.go", "*.rs", "*.lua", "*.toml", "*.md" },
  callback = function()
    local save_cursor = vim.fn.getpos(".")
    vim.cmd([[%s/\s\+$//e]])
    vim.fn.setpos(".", save_cursor)
  end,
})

-- Restore cursor position on reopen
augroup("RestoreCursor", { clear = true })
autocmd("BufReadPost", {
  group = "RestoreCursor",
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Terminal settings
augroup("TerminalSettings", { clear = true })
autocmd("TermOpen", {
  group = "TerminalSettings",
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.cmd("startinsert")
    vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", { buffer = true, desc = "Exit terminal mode" })
  end,
})
