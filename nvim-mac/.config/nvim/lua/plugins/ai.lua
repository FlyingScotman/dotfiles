-- AI Integration: folke/sidekick.nvim (CLI Agent Bridge)
-- Zero typing latency: connects Neovim directly to installed CLI agents
-- (claude, codex, opencode) with rich context passing ({this}, {file}, {selection}, diagnostics).
-- Copilot NES is disabled so no copilot-language-server is required.
return {
  {
    "folke/sidekick.nvim",
    opts = {
      nes = {
        enabled = false,
      },
      cli = {
        win = {
          layout = "right",
          split = {
            width = 80,
          },
        },
      },
    },
    keys = {
      -- Override <leader>as to show only installed CLIs (claude, codex, opencode)
      {
        "<leader>as",
        function()
          require("sidekick.cli").select({ filter = { installed = true } })
        end,
        desc = "Sidekick: Select Installed CLI",
      },
    },
  },
}
