return {
  -- Catppuccin Mocha theme (consistent with dotfiles & Ghostty)
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      flavour = "mocha",
      term_colors = true,
      styles = {
        comments = { "italic" },
        conditionals = { "italic" },
      },
      integrations = {
        blink_cmp = true,
        dap = true,
        dap_ui = true,
        flash = true,
        gitsigns = true,
        grug_far = true,
        harpoon = true,
        mason = true,
        mini = { enabled = true },
        neotest = true,
        noice = true,
        snacks = true,
        treesitter = true,
        treesitter_context = true,
        trouble = true,
        which_key = true,
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "catppuccin-mocha",
    },
  },

  -- Sticky function/struct/impl header at top of window
  {
    "nvim-treesitter/nvim-treesitter-context",
    opts = {
      max_lines = 3,
      multiline_threshold = 1,
    },
  },

  -- Clean which-key group labels
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>r", group = "repl (python)", icon = " " },
        { "<leader>a", group = "ai (sidekick)", icon = " " },
      },
    },
  },

  -- Undo history in Snacks picker (<leader>su)
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>su",
        function()
          Snacks.picker.undo()
        end,
        desc = "Undo History",
      },
    },
  },
}
