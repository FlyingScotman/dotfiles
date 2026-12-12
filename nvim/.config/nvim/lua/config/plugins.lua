-- =============================================================================
-- lua/config/plugins.lua — Standalone plugin setup (Go, Rust, Python, Offline)
-- =============================================================================

-- COLORSCHEME — Catppuccin Mocha
local ok_colorscheme, colorscheme = pcall(require, "catppuccin")
if ok_colorscheme then
  colorscheme.setup({
    flavour = "mocha",
    transparent_background = false,
    styles = { comments = { "italic" } },
  })
  vim.cmd("colorscheme catppuccin-mocha")
end

-- STATUS LINE — Lualine
local ok_ll, lualine = pcall(require, "lualine")
if ok_ll then
  lualine.setup({
    options = {
      theme = "catppuccin",
      icons_enabled = vim.g.have_nerd_font == true,
      component_separators = { left = "", right = "" },
      section_separators = { left = "", right = "" },
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = { "branch", "diff", "diagnostics" },
      lualine_c = { { "filename", path = 1 } },
      lualine_x = { "filetype" },
      lualine_y = { "progress" },
      lualine_z = { "location" },
    },
  })
end

-- TELESCOPE
local ok_tele, telescope = pcall(require, "telescope")
if ok_tele then
  telescope.setup({
    defaults = {
      layout_config = { horizontal = { preview_width = 0.55 } },
      file_ignore_patterns = {
        "node_modules", ".git/", "__pycache__", "%.pyc",
        "%.egg%-info", "venv/", ".venv/", "dist/", "build/", "target/",
      },
      mappings = {
        i = {
          ["<C-k>"] = "move_selection_previous",
          ["<C-j>"] = "move_selection_next",
          ["<C-q>"] = "send_to_qflist",
          ["<Esc>"] = "close",
        },
      },
    },
    pickers = { find_files = { hidden = true } },
  })
  pcall(telescope.load_extension, "fzf")
  pcall(telescope.load_extension, "ui-select")
end

-- TREESITTER & CONTEXT
local ok_ts, treesitter = pcall(require, "nvim-treesitter.configs")
if ok_ts then
  treesitter.setup({
    ensure_installed = {},
    highlight = { enable = true, additional_vim_regex_highlighting = false },
    indent = { enable = true },
    incremental_selection = {
      enable = true,
      keymaps = {
        init_selection = "<C-space>",
        node_incremental = "<C-space>",
        scope_incremental = false,
        node_decremental = "<M-space>",
      },
    },
  })
end

local ok_tsc, ts_context = pcall(require, "treesitter-context")
if ok_tsc then
  ts_context.setup({ max_lines = 3, multiline_threshold = 1 })
end

-- AUTOCOMPLETION — nvim-cmp (Tab accepts, Enter never hijacks newlines, C-j/C-k navigate)
local ok_cmp, cmp = pcall(require, "cmp")
local ok_snip, luasnip = pcall(require, "luasnip")

if ok_snip then
  pcall(function()
    require("luasnip.loaders.from_vscode").lazy_load()
  end)
end

if ok_cmp then
  cmp.setup({
    snippet = {
      expand = function(args)
        if ok_snip then
          luasnip.lsp_expand(args.body)
        end
      end,
    },
    mapping = cmp.mapping.preset.insert({
      ["<C-k>"] = cmp.mapping.select_prev_item(),
      ["<C-j>"] = cmp.mapping.select_next_item(),
      ["<C-b>"] = cmp.mapping.scroll_docs(-4),
      ["<C-f>"] = cmp.mapping.scroll_docs(4),
      ["<C-Space>"] = cmp.mapping.complete(),
      ["<C-e>"] = cmp.mapping.abort(),
      ["<CR>"] = cmp.mapping.confirm({ select = false }),
      ["<Tab>"] = cmp.mapping(function(fallback)
        if cmp.visible() then
          cmp.confirm({ select = true })
        elseif ok_snip and luasnip.expand_or_jumpable() then
          luasnip.expand_or_jump()
        else
          fallback()
        end
      end, { "i", "s" }),
      ["<S-Tab>"] = cmp.mapping(function(fallback)
        if ok_snip and luasnip.jumpable(-1) then
          luasnip.jump(-1)
        else
          fallback()
        end
      end, { "i", "s" }),
    }),
    sources = cmp.config.sources({
      { name = "nvim_lsp" },
      { name = "luasnip" },
      { name = "crates" },
    }, {
      { name = "buffer" },
      { name = "path" },
    }),
    formatting = {
      format = function(entry, item)
        local source_names = {
          nvim_lsp = "[LSP]",
          luasnip = "[Snip]",
          crates = "[Crate]",
          buffer = "[Buf]",
          path = "[Path]",
        }
        item.menu = source_names[entry.source.name] or ""
        return item
      end,
    },
  })
end

-- GIT SIGNS
local ok_gs, gitsigns = pcall(require, "gitsigns")
if ok_gs then
  gitsigns.setup({
    signs = {
      add = { text = "│" },
      change = { text = "│" },
      delete = { text = "_" },
      topdelete = { text = "‾" },
      changedelete = { text = "~" },
    },
    on_attach = function(bufnr)
      local gs = package.loaded.gitsigns
      local function bmap(mode, l, r, opts)
        opts = opts or {}
        opts.buffer = bufnr
        vim.keymap.set(mode, l, r, opts)
      end

      bmap("n", "]c", function()
        if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
      end, { desc = "Next git hunk" })
      bmap("n", "[c", function()
        if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
      end, { desc = "Prev git hunk" })

      bmap("n", "<leader>hs", gs.stage_hunk, { desc = "Stage hunk" })
      bmap("n", "<leader>hr", gs.reset_hunk, { desc = "Reset hunk" })
      bmap("n", "<leader>hS", gs.stage_buffer, { desc = "Stage buffer" })
      bmap("n", "<leader>hR", gs.reset_buffer, { desc = "Reset buffer" })
      bmap("n", "<leader>hp", gs.preview_hunk, { desc = "Preview hunk" })
      bmap("n", "<leader>hi", gs.preview_hunk_inline, { desc = "Preview hunk inline" })
      bmap("n", "<leader>hb", function() gs.blame_line({ full = true }) end, { desc = "Blame line" })
      bmap("n", "<leader>hd", gs.diffthis, { desc = "Diff against index" })
      bmap("n", "<leader>hD", function() gs.diffthis("@") end, { desc = "Diff against last commit" })
      bmap("n", "<leader>hQ", function() gs.setqflist("all") end, { desc = "All hunks to qf" })
      bmap("n", "<leader>hq", gs.setqflist, { desc = "Hunks to qf" })
      bmap("n", "<leader>tb", gs.toggle_current_line_blame, { desc = "Toggle inline blame" })
      bmap("n", "<leader>tw", gs.toggle_word_diff, { desc = "Toggle word diff" })
      bmap("v", "<leader>hs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, { desc = "Stage selection" })
      bmap("v", "<leader>hr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, { desc = "Reset selection" })
      bmap({ "o", "x" }, "ih", gs.select_hunk, { desc = "Select hunk" })
    end,
  })
end

-- COMMENT / AUTOPAIRS / SURROUND / FLASH / TROUBLE / HARPOON2 / CRATES / WHICH-KEY
local ok_comment, comment = pcall(require, "Comment")
if ok_comment then comment.setup() end

local ok_ap, autopairs = pcall(require, "nvim-autopairs")
if ok_ap then
  autopairs.setup({ check_ts = true })
  if ok_cmp then
    local cmp_ap = require("nvim-autopairs.completion.cmp")
    cmp.event:on("confirm_done", cmp_ap.on_confirm_done())
  end
end

local ok_surround, surround = pcall(require, "nvim-surround")
if ok_surround then surround.setup({}) end

local ok_flash, flash = pcall(require, "flash")
if ok_flash then flash.setup({}) end

local ok_trouble, trouble = pcall(require, "trouble")
if ok_trouble then trouble.setup({}) end

local ok_harp, harpoon = pcall(require, "harpoon")
if ok_harp then harpoon:setup({ settings = { save_on_toggle = true } }) end

local ok_crates, crates = pcall(require, "crates")
if ok_crates and not vim.g.neovim_offline then
  crates.setup({
    completion = { cmp = { enabled = true } },
    lsp = { enabled = true, actions = true, completion = true, hover = true },
  })
end

local ok_wk, wk = pcall(require, "which-key")
if ok_wk then
  wk.setup({
    delay = 300,
    icons = { mappings = vim.g.have_nerd_font == true },
    spec = {
      { "<leader>s", group = "[S]earch", mode = { "n", "v" } },
      { "<leader>t", group = "[T]oggle" },
      { "<leader>h", group = "Git [H]unk", mode = { "n", "v" } },
      { "gr", group = "[G]oto LSP", mode = { "n" } },
      { "<leader>c", group = "[C]ode / LSP" },
      { "<leader>g", group = "[G]it" },
      { "<leader>d", group = "[D]ebug (DAP)" },
      { "<leader>r", group = "[R]EPL (Python)" },
      { "<leader>x", group = "Trouble / Black-hole" },
    },
  })
end

-- TOGGLETERM
local ok_toggle, toggle = pcall(require, "toggleterm")
if ok_toggle then
  local terminal_shell = vim.g.toggleterm_shell
  if not terminal_shell or terminal_shell == "" then
    terminal_shell = vim.fn.exepath("bash")
    if terminal_shell == "" then terminal_shell = nil end
  end

  toggle.setup({
    open_mapping = [[<C-s>]],
    size = function(term)
      if term.direction == "horizontal" then
        return math.floor(vim.o.lines * 0.35)
      elseif term.direction == "vertical" then
        return math.floor(vim.o.columns * 0.45)
      end
      return 20
    end,
    shell = terminal_shell,
    close_on_exit = false,
    direction = "horizontal",
    shade_terminals = true,
    shading_factor = 2,
    start_in_insert = true,
    insert_mappings = false,
    terminal_mappings = true,
    persist_size = true,
    float_opts = { border = "curved", winblend = 0 },
  })
end

-- TODO-COMMENTS / CONFORM / GUESS-INDENT / LSP_SIGNATURE
local ok_todo, todo_comments = pcall(require, "todo-comments")
if ok_todo then todo_comments.setup({ signs = false }) end

local ok_conform, conform = pcall(require, "conform")
if ok_conform then
  local paths = require("config.paths")
  conform.setup({
    notify_on_error = false,
    format_on_save = function(bufnr)
      local disable_filetypes = { c = true, cpp = true }
      if disable_filetypes[vim.bo[bufnr].filetype] then return nil end
      if vim.bo[bufnr].filetype == "python" and paths.is_network_buffer(bufnr) then
        return nil
      end
      return { timeout_ms = 500, lsp_format = "fallback" }
    end,
    formatters_by_ft = {
      go = { "goimports", "gofumpt" },
      python = { "ruff_organize_imports", "ruff_format" },
      rust = { "rustfmt", lsp_format = "fallback" },
      lua = { "stylua" },
    },
  })
end

local ok_guess, guess_indent = pcall(require, "guess-indent")
if ok_guess then guess_indent.setup({}) end

local ok_lspsig, lsp_signature = pcall(require, "lsp_signature")
if ok_lspsig then
  lsp_signature.setup({
    bind = true,
    floating_window = true,
    handler_opts = { border = "rounded" },
    toggle_key = "<C-k>",
  })
end

-- DEBUG — nvim-dap + dap-python + dap-go + dap-ui
local ok_dap, dap = pcall(require, "dap")
local ok_dap_py, dap_python = pcall(require, "dap-python")
local ok_dap_go, dap_go = pcall(require, "dap-go")
local ok_dapui, dapui = pcall(require, "dapui")

if ok_dap then
  vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
  vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
  vim.fn.sign_define("DapLogPoint", { text = "◇", texthl = "DiagnosticInfo" })
  vim.fn.sign_define("DapStopped", { text = "→", texthl = "DiagnosticOk", linehl = "DiffAdd" })
  vim.fn.sign_define("DapBreakpointRejected", { text = "○", texthl = "DiagnosticHint" })
end

if ok_dap and ok_dap_py then
  dap_python.setup("python")
  dap_python.test_runner = "pytest"
end

if ok_dap and ok_dap_go then
  dap_go.setup()
end

if ok_dap and ok_dapui then
  dapui.setup({
    layouts = {
      {
        elements = {
          { id = "scopes", size = 0.4 },
          { id = "breakpoints", size = 0.15 },
          { id = "stacks", size = 0.25 },
          { id = "watches", size = 0.2 },
        },
        position = "left",
        size = 40,
      },
      {
        elements = {
          { id = "repl", size = 0.5 },
          { id = "console", size = 0.5 },
        },
        position = "bottom",
        size = 12,
      },
    },
  })

  dap.listeners.after.event_initialized["dapui_config"] = function() dapui.open() end
  dap.listeners.before.event_terminated["dapui_config"] = function() dapui.close() end
  dap.listeners.before.event_exited["dapui_config"] = function() dapui.close() end
end

-- REPL — iron.nvim (# %% Jupyter-style cells for Python)
local ok_iron, iron = pcall(require, "iron.core")
if ok_iron then
  local common = require("iron.fts.common")
  local py_cmd = vim.fn.executable("ipython") == 1 and { "ipython", "--no-autoindent" } or { "python" }
  iron.setup({
    config = {
      scratch_repl = true,
      repl_definition = {
        python = {
          command = py_cmd,
          format = common.bracketed_paste_python,
          block_dividers = { "# %%", "#%%" },
          env = { PYTHON_BASIC_REPL = "1" },
        },
      },
      repl_open_cmd = require("iron.view").split.vertical.botright("50%"),
    },
    keymaps = {
      send_motion = "<leader>rc",
      visual_send = "<leader>rv",
      send_file = "<leader>rf",
      send_line = "<leader>rl",
      send_paragraph = "<leader>rp",
      send_code_block = "<leader>rb",
      send_code_block_and_move = "<leader>rB",
      send_until_cursor = "<leader>ru",
      send_mark = "<leader>rm",
      mark_motion = "<leader>rMc",
      mark_visual = "<leader>rMv",
      remove_mark = "<leader>rMd",
      interrupt = "<leader>ri",
      exit = "<leader>rq",
      clear = "<leader>rx",
    },
    highlight = { italic = true },
    ignore_blank_lines = true,
  })
end
