# dotfiles

Two aligned Neovim configurations for **Go, Rust, and Python** development, sharing the same core editing ergonomics, Catppuccin Mocha palette, clean OS clipboard rules, Flash jump, Harpoon 2, Python `# %%` cell REPL (`iron.nvim`), and DAP F-keys:

| Target | Directory | Base | Notes |
| --- | --- | --- | --- |
| **MacBook** | [`nvim-mac/.config/nvim`](nvim-mac/.config/nvim) | LazyVim v16 | Full Go/Rust/Python extras, `blink.cmp`, `snacks.nvim`, `neotest`, `rustaceanvim`, `sidekick.nvim` AI CLI bridge, `vim-tmux-navigator` |
| **Work Windows (Offline)** | [`nvim/.config/nvim`](nvim/.config/nvim) | Standalone Lua (no LazyVim) | Zero-network offline mode, pure-Lua plugins, built-in `netrw` (`<leader>e`), `G:\`/UNC Ruff bypass |
| **Windows Offline Zip Bundle** | [`windows-offline/`](windows-offline/) + GitHub Release | Pre-bundled `.zip` + `.bat` | Download one `.zip` in browser, unzip, run `install-windows.bat` |

## Quickstart

### MacBook
```sh
stow nvim-mac
# or copy nvim-mac/.config/nvim -> ~/.config/nvim
```
Make sure `macos-option-as-alt = true` is set in `~/.config/ghostty/config`.

### Work Windows (strict offline)
1. Download `nvim-windows-offline.zip` from **GitHub Releases** in your browser.
2. Unzip it anywhere (e.g. `Downloads\nvim-windows-offline`).
3. Double-click **`install-windows.bat`** (or run `.\install-windows.ps1` in PowerShell).
   - Backs up any existing `%LOCALAPPDATA%\nvim`
   - Installs config + all pre-bundled latest plugins to `%LOCALAPPDATA%\nvim-data\site\pack\manual\{start,opt}`
   - Enables `vim.g.neovim_offline = true` in `lua\config\local.lua`
   - Checks external Go / Rust / Python tools on `PATH` and runs a headless startup smoke test

### Rebuilding the Windows Offline Bundle
On any connected Mac/Linux machine:
```sh
./scripts/build-windows-offline-bundle.sh dist/nvim-windows-offline.zip
```

## Keybindings Infographic
Open [`docs/cheatsheet.html`](docs/cheatsheet.html) in any browser for an interactive, filterable visual guide.
