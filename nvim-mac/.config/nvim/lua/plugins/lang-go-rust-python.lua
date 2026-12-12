return {
  -- Ensure all Go / Rust / Python language servers, formatters, linters & debuggers are installed
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        -- Go
        "gopls",
        "gofumpt",
        "goimports",
        "golangci-lint",
        "delve",
        "gomodifytags",
        "impl",
        -- Python
        "basedpyright",
        "ruff",
        "debugpy",
        -- Rust
        "codelldb",
        -- Lua / Config
        "lua-language-server",
        "stylua",
      })
    end,
  },

  -- Treesitter parsers for Go, Rust, Python + everyday config formats
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "go",
        "gomod",
        "gowork",
        "gosum",
        "rust",
        "ron",
        "python",
        "toml",
        "json",
        "yaml",
        "markdown",
        "markdown_inline",
        "bash",
        "sql",
        "dockerfile",
        "diff",
        "gitcommit",
        "gitignore",
      })
    end,
  },

  -- LSP tuning: basedpyright standard mode (strict signal, low noise) + ruff
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = true },
      servers = {
        basedpyright = {
          settings = {
            basedpyright = {
              analysis = {
                typeCheckingMode = "standard",
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                autoImportCompletions = true,
                diagnosticMode = "openFilesOnly",
              },
            },
          },
        },
        ruff = {
          init_options = {
            settings = {
              lineLength = 88,
              logLevel = "error",
            },
          },
        },
      },
    },
  },

  -- Formatting on save via conform.nvim
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        go = { "goimports", "gofumpt" },
        python = { "ruff_organize_imports", "ruff_format" },
        rust = { "rustfmt", lsp_format = "fallback" },
        toml = { "taplo" },
      },
    },
  },

  -- Rust: rustaceanvim with Clippy check + handy RustLsp shortcuts
  {
    "mrcjkb/rustaceanvim",
    opts = {
      server = {
        on_attach = function(_, bufnr)
          local function rmap(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = "Rust: " .. desc })
          end
          rmap("<leader>cR", function()
            vim.cmd.RustLsp("codeAction")
          end, "Code Action")
          rmap("<leader>cE", function()
            vim.cmd.RustLsp("explainError")
          end, "Explain Error")
          rmap("<leader>cM", function()
            vim.cmd.RustLsp("expandMacro")
          end, "Expand Macro")
          rmap("<leader>cC", function()
            vim.cmd.RustLsp("openCargo")
          end, "Open Cargo.toml")
          rmap("<leader>cP", function()
            vim.cmd.RustLsp("parentModule")
          end, "Parent Module")
          rmap("<leader>dr", function()
            vim.cmd.RustLsp("debuggables")
          end, "Debuggables")
          rmap("<leader>tR", function()
            vim.cmd.RustLsp("runnables")
          end, "Runnables")
        end,
        default_settings = {
          ["rust-analyzer"] = {
            check = {
              command = "clippy",
              extraArgs = { "--no-deps" },
            },
            cargo = {
              allFeatures = true,
              loadOutDirsFromCheck = true,
              buildScripts = { enable = true },
            },
            procMacro = { enable = true },
            inlayHints = {
              bindingModeHints = { enable = false },
              chainingHints = { enable = true },
              closingBraceHints = { enable = true, minLines = 25 },
              parameterHints = { enable = true },
              typeHints = { enable = true },
            },
          },
        },
      },
    },
  },

  -- Neotest: enable -race for Go tests & pytest for Python
  {
    "nvim-neotest/neotest",
    opts = {
      adapters = {
        ["neotest-golang"] = {
          go_test_args = { "-v", "-race", "-count=1", "-timeout=60s" },
          dap_go_enabled = true,
        },
        ["neotest-python"] = {
          runner = "pytest",
        },
      },
    },
  },

  -- DAP Python: cleanly locate Mason's debugpy-adapter or venv python
  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    config = function()
      local mason_debugpy = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
      if vim.fn.executable(mason_debugpy) == 1 then
        require("dap-python").setup(mason_debugpy)
      else
        require("dap-python").setup("debugpy-adapter")
      end
      require("dap-python").test_runner = "pytest"
    end,
  },
}
