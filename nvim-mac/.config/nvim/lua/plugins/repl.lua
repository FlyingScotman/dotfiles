-- Jupyter-style # %% Python REPL via iron.nvim (ported from dotfiles)
local function python_repl_cmd()
  -- 1. Project virtualenv ipython if present
  local venv_ipython = vim.fn.getcwd() .. "/.venv/bin/ipython"
  if vim.fn.executable(venv_ipython) == 1 then
    return { venv_ipython, "--no-autoindent" }
  end
  -- 2. uv project: run ipython inside project environment
  if vim.fn.executable("uv") == 1 and vim.fn.filereadable(vim.fn.getcwd() .. "/pyproject.toml") == 1 then
    return { "uv", "run", "--with", "ipython", "ipython", "--no-autoindent" }
  end
  -- 3. Global ipython (installed via `uv tool install ipython`)
  if vim.fn.executable("ipython") == 1 then
    return { "ipython", "--no-autoindent" }
  end
  return { "python3" }
end

return {
  {
    "Vigemus/iron.nvim",
    ft = { "python" },
    cmd = { "IronRepl", "IronRestart", "IronFocus", "IronHide" },
    keys = {
      { "<leader>rr", "<cmd>IronRepl<CR>", desc = "REPL: Open / Focus", ft = "python" },
      { "<leader>rR", "<cmd>IronRestart<CR>", desc = "REPL: Restart", ft = "python" },
      { "<leader>rh", "<cmd>IronHide<CR>", desc = "REPL: Hide", ft = "python" },
      { "<leader>r]", [[/^# %%<CR>:nohlsearch<CR>]], desc = "REPL: Next # %% cell", ft = "python", silent = true },
      { "<leader>r[", [[?^# %%<CR>:nohlsearch<CR>]], desc = "REPL: Prev # %% cell", ft = "python", silent = true },
    },
    config = function()
      local iron = require("iron.core")
      local common = require("iron.fts.common")
      local view = require("iron.view")

      iron.setup({
        config = {
          scratch_repl = true,
          repl_definition = {
            python = {
              command = python_repl_cmd,
              format = common.bracketed_paste_python,
              block_dividers = { "# %%", "#%%" },
              env = { PYTHON_BASIC_REPL = "1" },
            },
          },
          repl_open_cmd = view.split.vertical.botright("45%"),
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
          interrupt = "<leader>ri",
          exit = "<leader>rq",
          clear = "<leader>rx",
        },
        highlight = { italic = true },
        ignore_blank_lines = true,
      })
    end,
  },
}
