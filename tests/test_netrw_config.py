from pathlib import Path
import re
import unittest


ROOT = Path(__file__).resolve().parents[1]
WIN_NVIM = ROOT / "nvim" / ".config" / "nvim"
MAC_NVIM = ROOT / "nvim-mac" / ".config" / "nvim"


class NeovimConfigTests(unittest.TestCase):
    def test_windows_leader_explorer_keeps_netrw_plugin_enabled(self):
        keymaps = (WIN_NVIM / "lua" / "config" / "keymaps.lua").read_text(encoding="utf-8")
        lazy_config = (WIN_NVIM / "lua" / "config" / "lazy.lua").read_text(encoding="utf-8")

        self.assertIn('map("n", "<leader>e", vim.cmd.Ex', keymaps)
        self.assertNotIn('"netrwPlugin"', lazy_config)

    def test_windows_config_supports_go_rust_python(self):
        lsp = (WIN_NVIM / "lua" / "config" / "lsp.lua").read_text(encoding="utf-8")
        plugins = (WIN_NVIM / "lua" / "config" / "plugins.lua").read_text(encoding="utf-8")
        lazy_config = (WIN_NVIM / "lua" / "config" / "lazy.lua").read_text(encoding="utf-8")

        for server in ("gopls", "basedpyright", "pyright", "ruff", "rust_analyzer"):
            self.assertIn(server, lsp)
        self.assertIn("leoluz/nvim-dap-go", lazy_config)
        self.assertIn("folke/flash.nvim", lazy_config)
        self.assertIn("folke/trouble.nvim", lazy_config)
        self.assertIn("gofumpt", plugins)
        self.assertIn("ruff_format", plugins)

    def test_windows_installer_files_exist(self):
        self.assertTrue((ROOT / "windows-offline" / "install-windows.bat").is_file())
        self.assertTrue((ROOT / "windows-offline" / "install-windows.ps1").is_file())
        self.assertTrue((ROOT / "scripts" / "build-windows-offline-bundle.sh").is_file())

    def test_mac_lazyvim_config_has_go_rust_python_extras(self):
        lazyvim_json = (MAC_NVIM / "lazyvim.json").read_text(encoding="utf-8")
        for extra in (
            "lazyvim.plugins.extras.lang.go",
            "lazyvim.plugins.extras.lang.python",
            "lazyvim.plugins.extras.lang.rust",
            "lazyvim.plugins.extras.dap.core",
            "lazyvim.plugins.extras.test.core",
            "lazyvim.plugins.extras.ai.sidekick",
        ):
            self.assertIn(extra, lazyvim_json)

    def test_windows_lazy_plugins_parse_cleanly(self):
        lazy_config = (WIN_NVIM / "lua" / "config" / "lazy.lua").read_text(encoding="utf-8")
        repos = re.findall(r'plugin\(\s*"([^"]+)"', lazy_config)
        self.assertGreaterEqual(len(repos), 30)


if __name__ == "__main__":
    unittest.main()
