-- Keymaps are automatically loaded on the VeryLazy event.
-- LazyVim defaults: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

local map = vim.keymap.set

-- Fast exit from insert mode
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })

-- Keep cursor centered on jumps and searches
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down & center" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up & center" })
map("n", "n", "nzzzv", { desc = "Next match & center" })
map("n", "N", "Nzzzv", { desc = "Prev match & center" })
map("n", "J", "mzJ`z", { desc = "Join lines keeping cursor" })

-- Move selected lines in visual mode (works alongside <A-j>/<A-k>)
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Intentional system clipboard + black-hole register
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Yank line to system clipboard" })
map("x", "<leader>p", [["_dP]], { desc = "Paste without overwriting register" })
map({ "n", "v" }, "<leader>x", [["_d]], { desc = "Delete to black hole" })

-- Quick word replace across buffer
map("n", "<leader>R", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], {
  desc = "Replace word under cursor",
})

-- Built-in Neovim 0.12 Undotree (avoids clashing with LazyVim's <leader>u* toggles)
map("n", "<leader>U", function()
  vim.cmd.packadd("nvim.undotree")
  vim.cmd("Undotree")
end, { desc = "Toggle Undotree" })

-- Familiar diagnostics & IDE-style F-key aliases (consistent with Windows config)
map("n", "gl", vim.diagnostic.open_float, { desc = "Line diagnostic float" })
map("n", "<F2>", function()
  if pcall(require, "inc_rename") then
    return ":IncRename " .. vim.fn.expand("<cword>")
  end
  vim.schedule(vim.lsp.buf.rename)
  return ""
end, { expr = true, desc = "LSP Rename" })
map("n", "<F12>", vim.lsp.buf.definition, { desc = "Goto Definition" })
map("n", "<S-F12>", vim.lsp.buf.references, { desc = "Goto References" })

-- Debugger F-key cluster (alongside LazyVim's <leader>d* bindings)
map("n", "<F5>", function()
  require("dap").continue()
end, { desc = "Debug: Start / Continue" })
map("n", "<F9>", function()
  require("dap").toggle_breakpoint()
end, { desc = "Debug: Toggle Breakpoint" })
map("n", "<F10>", function()
  require("dap").step_over()
end, { desc = "Debug: Step Over" })
map("n", "<F11>", function()
  require("dap").step_into()
end, { desc = "Debug: Step Into" })
map("n", "<S-F11>", function()
  require("dap").step_out()
end, { desc = "Debug: Step Out" })
