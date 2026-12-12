-- =============================================================================
-- lua/config/keymaps.lua — Keymaps (aligned with MacBook LazyVim where possible)
-- =============================================================================

local map = vim.keymap.set

-- GENERAL EDITING
map("i", "jk", "<Esc>", { desc = "Exit insert mode" })
map("n", "Q", "<nop>", { desc = "Disabled: ex mode" })
map("n", "J", "mzJ`z", { desc = "Join line, keep cursor" })
map("n", "<Esc>", "<cmd>nohlsearch<CR><Esc>", { desc = "Clear search highlights" })

-- MOVEMENT — Center cursor after scrolling / searching
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down, center" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up, center" })
map("n", "n", "nzzzv", { desc = "Next search, center" })
map("n", "N", "Nzzzv", { desc = "Prev search, center" })

-- WINDOW / SPLIT NAVIGATION
map("n", "<C-h>", "<C-w><C-h>", { desc = "Focus left window" })
map("n", "<C-l>", "<C-w><C-l>", { desc = "Focus right window" })
map("n", "<C-j>", "<C-w><C-j>", { desc = "Focus lower window" })
map("n", "<C-k>", "<C-w><C-k>", { desc = "Focus upper window" })

-- VISUAL MODE — Move lines
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- CLIPBOARD (clean OS clipboard: y/d stay internal)
map("x", "<leader>p", [["_dP]], { desc = "Paste without overwriting register" })
map({ "n", "v" }, "<leader>y", [["+y]], { desc = "Yank to system clipboard" })
map("n", "<leader>Y", [["+Y]], { desc = "Yank line to system clipboard" })
map({ "n", "v" }, "<leader>x", [["_d]], { desc = "Delete to black hole" })

-- QUICKFIX LIST
map("n", "<leader>j", "<cmd>cnext<CR>zz", { desc = "Next quickfix item" })
map("n", "<leader>k", "<cmd>cprev<CR>zz", { desc = "Prev quickfix item" })

-- REPLACE WORD
map("n", "<leader>R", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], {
  desc = "Replace word under cursor",
})

-- FILE EXPLORER (built-in netrw — required for strict offline Windows) & UNDOTREE
map("n", "<leader>e", vim.cmd.Ex, { desc = "Open file explorer (netrw)" })
map("n", "<leader>u", vim.cmd.UndotreeToggle, { desc = "Toggle undotree" })
map("n", "<leader>U", vim.cmd.UndotreeToggle, { desc = "Toggle undotree" })

-- TELESCOPE — <leader>s* search group (+ LazyVim-compatible <leader>ff / <leader>fg)
local ok_tele, builtin = pcall(require, "telescope.builtin")
if ok_tele then
  map("n", "<leader>sh", builtin.help_tags, { desc = "[S]earch [H]elp" })
  map("n", "<leader>sk", builtin.keymaps, { desc = "[S]earch [K]eymaps" })
  map("n", "<leader>sf", builtin.find_files, { desc = "[S]earch [F]iles" })
  map("n", "<leader>ff", builtin.find_files, { desc = "Find Files" })
  map("n", "<leader>ss", builtin.builtin, { desc = "[S]earch [S]elect Telescope" })
  map({ "n", "v" }, "<leader>sw", builtin.grep_string, { desc = "[S]earch current [W]ord" })
  map("n", "<leader>sg", builtin.live_grep, { desc = "[S]earch by [G]rep" })
  map("n", "<leader>fg", builtin.live_grep, { desc = "Live Grep" })
  map("n", "<leader>sd", builtin.diagnostics, { desc = "[S]earch [D]iagnostics" })
  map("n", "<leader>sr", builtin.resume, { desc = "[S]earch [R]esume" })
  map("n", "<leader>s.", builtin.oldfiles, { desc = "[S]earch Recent Files" })
  map("n", "<leader>sc", builtin.commands, { desc = "[S]earch [C]ommands" })
  map("n", "<leader><leader>", builtin.buffers, { desc = "Find existing buffers" })
  map("n", "<C-p>", builtin.git_files, { desc = "Find git-tracked files" })

  map("n", "<leader>sn", function()
    builtin.find_files({ cwd = vim.fn.stdpath("config") })
  end, { desc = "[S]earch [N]eovim config files" })
  map("n", "<leader>sN", function()
    builtin.live_grep({ cwd = vim.fn.stdpath("config") })
  end, { desc = "[S]earch (grep) [N]eovim config" })

  map("n", "<leader>/", function()
    builtin.current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
      winblend = 10,
      previewer = false,
    }))
  end, { desc = "[/] Fuzzily search in current buffer" })

  map("n", "<leader>s/", function()
    builtin.live_grep({ grep_open_files = true, prompt_title = "Live Grep in Open Files" })
  end, { desc = "[S]earch [/] in Open Files" })

  local ok_todo, _ = pcall(require, "todo-comments")
  if ok_todo then
    map("n", "<leader>st", "<cmd>TodoTelescope<CR>", { desc = "[S]earch [T]ODO comments" })
  end
end

-- TROUBLE (Diagnostics / Quickfix panel, aligned with LazyVim)
local ok_trouble, _ = pcall(require, "trouble")
if ok_trouble then
  map("n", "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Diagnostics (Trouble)" })
  map("n", "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", { desc = "Buffer Diagnostics (Trouble)" })
  map("n", "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", { desc = "Symbols (Trouble)" })
  map("n", "<leader>xq", "<cmd>Trouble qflist toggle<cr>", { desc = "Quickfix List (Trouble)" })
end

-- HARPOON 2 — Quick file pinning
local ok_harp, harpoon = pcall(require, "harpoon")
if ok_harp then
  map("n", "<leader>a", function() harpoon:list():add() end, { desc = "Harpoon: add file" })
  map("n", "<leader>H", function() harpoon:list():add() end, { desc = "Harpoon: add file" })
  map("n", "<leader>o", function() harpoon.ui:toggle_quick_menu(harpoon:list()) end, { desc = "Harpoon: open menu" })
  for i = 1, 9 do
    map("n", "<leader>" .. i, function() harpoon:list():select(i) end, { desc = "Harpoon: file " .. i })
  end
end

-- FLASH — Fast jump anywhere on screen (matches MacBook LazyVim)
local ok_flash, flash = pcall(require, "flash")
if ok_flash then
  map({ "n", "x", "o" }, "s", function() flash.jump() end, { desc = "Flash jump" })
  map({ "n", "x", "o" }, "S", function() flash.treesitter() end, { desc = "Flash Treesitter" })
  map("o", "r", function() flash.remote() end, { desc = "Remote Flash" })
  map({ "o", "x" }, "R", function() flash.treesitter_search() end, { desc = "Treesitter Search" })
end

-- GIT — Fugitive
map("n", "<leader>gs", vim.cmd.Git, { desc = "Git status (Fugitive)" })
map("n", "<leader>gc", "<cmd>Git commit<CR>", { desc = "Git commit" })

-- TERMINAL
map("t", "<C-w>", "<C-\\><C-n><C-w>", { desc = "Terminal: exit + window cmd" })
map("t", "<C-Up>", "<cmd>resize +5<CR>", { desc = "Increase terminal height" })
map("t", "<C-Down>", "<cmd>resize -5<CR>", { desc = "Decrease terminal height" })
map("n", "<C-Up>", "<cmd>resize +5<CR>", { desc = "Increase window height" })
map("n", "<C-Down>", "<cmd>resize -5<CR>", { desc = "Decrease window height" })

-- FORMAT — <leader>f and <leader>cf (LazyVim alias)
local function format_buffer()
  local ok, conform = pcall(require, "conform")
  local paths = require("config.paths")
  if vim.bo.filetype == "python" and paths.is_network_buffer(0) then
    vim.lsp.buf.format({
      async = true,
      filter = function(client)
        return client.name ~= "ruff"
      end,
    })
  elseif ok then
    conform.format({ async = true, lsp_format = "fallback" })
  else
    vim.lsp.buf.format({ async = true })
  end
end

map("n", "<leader>f", format_buffer, { desc = "Format buffer" })
map("n", "<leader>cf", format_buffer, { desc = "Format buffer" })

-- DEBUG (DAP) — F-key cluster + <leader>d*
local ok_dap, dap = pcall(require, "dap")
if ok_dap then
  map("n", "<F5>", dap.continue, { desc = "Debug: Start / Continue" })
  map("n", "<F9>", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
  map("n", "<F10>", dap.step_over, { desc = "Debug: Step Over" })
  map("n", "<F11>", dap.step_into, { desc = "Debug: Step Into" })
  map("n", "<S-F11>", dap.step_out, { desc = "Debug: Step Out" })
  map("n", "<leader>db", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
  map("n", "<leader>dc", dap.continue, { desc = "Debug: Start / Continue" })
  map("n", "<leader>dB", function()
    dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
  end, { desc = "Debug: Conditional Breakpoint" })
  map("n", "<leader>dl", function()
    dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
  end, { desc = "Debug: Log Point" })
  map("n", "<leader>dr", dap.repl.open, { desc = "Debug: Open REPL" })
  map("n", "<leader>dx", dap.terminate, { desc = "Debug: Terminate" })

  local ok_dapgo, dap_go = pcall(require, "dap-go")
  if ok_dapgo then
    map("n", "<leader>dt", dap_go.debug_test, { desc = "Debug: Nearest Go test" })
    map("n", "<leader>dT", dap_go.debug_last_test, { desc = "Debug: Last Go test" })
  end

  local ok_dapui, dapui = pcall(require, "dapui")
  if ok_dapui then
    map("n", "<leader>du", dapui.toggle, { desc = "Debug: Toggle UI" })
    map({ "n", "v" }, "<leader>de", dapui.eval, { desc = "Debug: Evaluate expression" })
  end
end

-- IRON.NVIM — Python REPL / # %% cells (<leader>r* group)
map("n", "<leader>rr", "<cmd>IronRepl<CR><Esc>", { desc = "REPL: Open / focus REPL" })
map("n", "<leader>rR", "<cmd>IronRestart<CR>", { desc = "REPL: Restart" })
map("n", "<leader>rh", "<cmd>IronHide<CR>", { desc = "REPL: Hide REPL window" })
map("n", "<leader>r]", [[/^# %%<CR>:nohlsearch<CR>]], { desc = "REPL: Next cell marker", silent = true })
map("n", "<leader>r[", [[?^# %%<CR>:nohlsearch<CR>]], { desc = "REPL: Prev cell marker", silent = true })
