#Requires -Version 5.1
<#
.SYNOPSIS
  Installs the standalone Neovim config and all pre-bundled plugins for strict offline Windows use.
.DESCRIPTION
  - Backs up existing %LOCALAPPDATA%\nvim (if any)
  - Copies nvim config -> %LOCALAPPDATA%\nvim
  - Copies pre-bundled lazy.nvim -> %LOCALAPPDATA%\nvim-data\site\pack\manual\start\lazy.nvim
  - Copies all pre-bundled plugins -> %LOCALAPPDATA%\nvim-data\site\pack\manual\opt\<plugin>
  - Enables offline mode in lua\config\local.lua (preserving existing custom local.lua if present)
  - Checks external Go / Rust / Python CLI tools on PATH and runs a headless startup check
#>

[CmdletBinding()]
param(
    [switch]$SkipSmokeTest
)

$ErrorActionPreference = "Stop"

$BundleRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceConfig = Join-Path $BundleRoot "nvim"
$SourceStart = Join-Path $BundleRoot "plugins\start"
$SourceOpt = Join-Path $BundleRoot "plugins\opt"

$TargetConfig = Join-Path $env:LOCALAPPDATA "nvim"
$TargetData = Join-Path $env:LOCALAPPDATA "nvim-data"
$TargetManual = Join-Path $TargetData "site\pack\manual"
$TargetStart = Join-Path $TargetManual "start"
$TargetOpt = Join-Path $TargetManual "opt"

if (-not (Test-Path $SourceConfig)) {
    throw "Bundled 'nvim' config directory not found next to install-windows.ps1 ($SourceConfig)."
}
if (-not (Test-Path $SourceStart) -or -not (Test-Path $SourceOpt)) {
    throw "Bundled 'plugins\start' or 'plugins\opt' not found. Download the built nvim-windows-offline.zip release archive."
}

$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"

# 1. Preserve existing local.lua if user customized it
$ExistingLocalLua = Join-Path $TargetConfig "lua\config\local.lua"
$SavedLocalLuaContent = $null
if (Test-Path $ExistingLocalLua) {
    $SavedLocalLuaContent = Get-Content -Raw -Path $ExistingLocalLua
}

# 2. Backup existing Neovim config
if (Test-Path $TargetConfig) {
    $BackupConfig = "${TargetConfig}.bak-${Timestamp}"
    Write-Host "[1/5] Backing up existing config -> $BackupConfig" -ForegroundColor Cyan
    Move-Item -Path $TargetConfig -Destination $BackupConfig
} else {
    Write-Host "[1/5] No existing Neovim config found (fresh install)" -ForegroundColor Cyan
}

# 3. Copy Neovim config
Write-Host "[2/5] Installing Neovim config -> $TargetConfig" -ForegroundColor Cyan
Copy-Item -Path $SourceConfig -Destination $TargetConfig -Recurse -Force

# 4. Copy bundled plugins into pack/manual/{start,opt}
Write-Host "[3/5] Installing pre-bundled plugins -> $TargetManual" -ForegroundColor Cyan
New-Item -ItemType Directory -Path $TargetStart -Force | Out-Null
New-Item -ItemType Directory -Path $TargetOpt -Force | Out-Null

# Refresh bundled start plugins (lazy.nvim)
Get-ChildItem -Path $SourceStart -Directory | ForEach-Object {
    $Dest = Join-Path $TargetStart $_.Name
    if (Test-Path $Dest) { Remove-Item -Path $Dest -Recurse -Force }
    Copy-Item -Path $_.FullName -Destination $Dest -Recurse -Force
}

# Refresh bundled opt plugins
$PluginCount = 0
Get-ChildItem -Path $SourceOpt -Directory | ForEach-Object {
    $Dest = Join-Path $TargetOpt $_.Name
    if (Test-Path $Dest) { Remove-Item -Path $Dest -Recurse -Force }
    Copy-Item -Path $_.FullName -Destination $Dest -Recurse -Force
    $PluginCount++
}
Write-Host "      Installed lazy.nvim + $PluginCount plugins cleanly." -ForegroundColor Green

# 5. Write lua\config\local.lua with offline mode enabled
$TargetLocalLua = Join-Path $TargetConfig "lua\config\local.lua"
Write-Host "[4/5] Configuring offline mode -> $TargetLocalLua" -ForegroundColor Cyan

if ($null -ne $SavedLocalLuaContent) {
    Set-Content -Path $TargetLocalLua -Value $SavedLocalLuaContent -Encoding UTF8
    if ($SavedLocalLuaContent -notmatch "neovim_offline\s*=\s*true") {
        Add-Content -Path $TargetLocalLua -Value "`nvim.g.neovim_offline = true" -Encoding UTF8
    }
    Write-Host "      Preserved your previous local.lua (offline mode ensured)." -ForegroundColor Green
} else {
    $GitBashCandidates = @(
        "C:\Program Files\Git\bin\bash.exe",
        "C:\Program Files (x86)\Git\bin\bash.exe",
        (Join-Path $env:LOCALAPPDATA "Programs\Git\bin\bash.exe")
    )
    $DetectedBash = $GitBashCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
    $BashLine = if ($DetectedBash) {
        $Escaped = $DetectedBash -replace "\\", "/"
        "vim.g.toggleterm_shell = `"$Escaped`""
    } else {
        '-- vim.g.toggleterm_shell = "C:/Program Files/Git/bin/bash.exe"'
    }

    $LocalLuaContent = @"
-- Local machine overrides (ignored by Git)
vim.g.neovim_offline = true

-- Set to true if your Windows Terminal uses a Nerd Font (e.g. JetBrainsMono Nerd Font)
-- vim.g.have_nerd_font = true

-- Shell for ToggleTerm (<C-s>)
$BashLine
"@
    Set-Content -Path $TargetLocalLua -Value $LocalLuaContent -Encoding UTF8
    Write-Host "      Created local.lua with vim.g.neovim_offline = true." -ForegroundColor Green
}

# Copy cheatsheet into %LOCALAPPDATA%\nvim if present in bundle
$SourceCheat = Join-Path $BundleRoot "cheatsheet.html"
if (Test-Path $SourceCheat) {
    Copy-Item -Path $SourceCheat -Destination (Join-Path $TargetConfig "cheatsheet.html") -Force
}

# 6. Check external CLI tools & run Neovim smoke test
Write-Host "[5/5] Checking external tools & Neovim startup..." -ForegroundColor Cyan

$ToolChecks = @(
    @{ Name = "nvim"; Group = "Core"; Desc = "Neovim 0.11+" },
    @{ Name = "git"; Group = "Core"; Desc = "Git" },
    @{ Name = "rg"; Group = "Core"; Desc = "ripgrep (Telescope live grep)" },
    @{ Name = "go"; Group = "Go"; Desc = "Go compiler" },
    @{ Name = "gopls"; Group = "Go"; Desc = "Go LSP" },
    @{ Name = "gofumpt"; Group = "Go"; Desc = "Go formatter" },
    @{ Name = "dlv"; Group = "Go"; Desc = "Delve Go debugger" },
    @{ Name = "rustc"; Group = "Rust"; Desc = "Rust compiler" },
    @{ Name = "rust-analyzer"; Group = "Rust"; Desc = "Rust LSP" },
    @{ Name = "python"; Group = "Python"; Desc = "Python runtime" },
    @{ Name = "basedpyright-langserver"; Group = "Python"; Desc = "Python LSP (or pyright)" },
    @{ Name = "pyright-langserver"; Group = "Python"; Desc = "Python LSP (fallback)" },
    @{ Name = "ruff"; Group = "Python"; Desc = "Python linter & formatter" },
    @{ Name = "ipython"; Group = "Python"; Desc = "Python REPL (# %% cells)" }
)

foreach ($Tool in $ToolChecks) {
    $Found = Get-Command $Tool.Name -ErrorAction SilentlyContinue
    if ($Found) {
        Write-Host ("  [OK]   {0,-24} ({1}) -> {2}" -f $Tool.Name, $Tool.Group, $Found.Source) -ForegroundColor Green
    } else {
        Write-Host ("  [MISS] {0,-24} ({1}) - {2}" -f $Tool.Name, $Tool.Group, $Tool.Desc) -ForegroundColor Yellow
    }
}

$NvimCmd = Get-Command nvim -ErrorAction SilentlyContinue
if (-not $SkipSmokeTest -and $NvimCmd) {
    Write-Host ""
    Write-Host "Running headless Neovim smoke test..." -ForegroundColor Cyan
    $env:NVIM_OFFLINE = "1"
    & nvim --headless "+lua print('Neovim offline startup OK!')" "+qa"
    if ($LASTEXITCODE -ne 0) {
        throw "Neovim headless smoke test exited with code $LASTEXITCODE"
    }
    Write-Host "Neovim started cleanly in offline mode!" -ForegroundColor Green
} elseif (-not $NvimCmd) {
    Write-Host ""
    Write-Host "NOTE: 'nvim' was not found on PATH yet. Install Neovim 0.11+ and run 'nvim'." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Config path : $TargetConfig" -ForegroundColor Gray
Write-Host "Plugins path: $TargetManual" -ForegroundColor Gray
if (Test-Path (Join-Path $TargetConfig "cheatsheet.html")) {
    Write-Host "Cheatsheet  : $(Join-Path $TargetConfig 'cheatsheet.html')" -ForegroundColor Gray
}
