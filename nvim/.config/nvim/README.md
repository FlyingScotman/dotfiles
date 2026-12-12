# Neovim configuration (Standalone / Offline-ready)

Neovim 0.11+ standalone configuration (no LazyVim) for **Go, Rust, Python, and Lua** development.
Supports normal online installation through `lazy.nvim` and a strict offline mode for locked-down work Windows machines that cannot clone from GitHub.

## Compatibility guarantees

- Pure-Lua/Vimscript plugin set — zero native C/Rust compilation needed on Windows.
- `<leader>e` uses Neovim's built-in `netrw` (`:Ex`).
- Ruff LSP and Ruff formatting are automatically skipped on `G:\` and UNC paths (`\\server\share\...`).
- `vim.g.have_nerd_font = false` by default (ASCII-safe diagnostics & statusline; set `true` in `local.lua` if using a Nerd Font).

## Fastest Windows offline install

Download `nvim-windows-offline.zip` from the repository's **GitHub Releases**, extract it, and run `install-windows.bat`.

## External CLI tools (install separately on PATH)

- Core: `git`, `rg` (ripgrep)
- Go: `go`, `gopls`, `goimports`, `gofumpt`, `dlv` (Delve)
- Rust: `rustc`, `cargo`, `rust-analyzer`, `rustfmt`
- Python: `python`, `basedpyright` (or `pyright`), `ruff`, `debugpy`, `ipython`
- Lua: `lua-language-server`, `stylua`
