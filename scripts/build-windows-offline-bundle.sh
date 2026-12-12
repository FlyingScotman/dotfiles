#!/usr/bin/env bash
set -euo pipefail

# Builds a self-contained nvim-windows-offline.zip containing:
#   - nvim/                     (standalone Neovim config from nvim/.config/nvim)
#   - plugins/start/lazy.nvim   (latest stable lazy.nvim)
#   - plugins/opt/<plugin>      (latest commits of every plugin listed in lazy.lua)
#   - install-windows.bat       (one-click Windows launcher)
#   - install-windows.ps1       (PowerShell installer with backup + healthcheck)
#   - cheatsheet.html           (interactive keybindings infographic, if present)
#   - MANIFEST.txt              (exact plugin commit SHAs + build timestamp)

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NVIM_SRC="$REPO_ROOT/nvim/.config/nvim"
LAZY_LUA="$NVIM_SRC/lua/config/lazy.lua"
OUT_ZIP="${1:-$REPO_ROOT/dist/nvim-windows-offline.zip}"

mkdir -p "$(dirname "$OUT_ZIP")"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

STAGE="$WORK_DIR/nvim-windows-offline"
mkdir -p "$STAGE/nvim" "$STAGE/plugins/start" "$STAGE/plugins/opt"

echo "==> Copying standalone Neovim config..."
cp -a "$NVIM_SRC/." "$STAGE/nvim/"
rm -f "$STAGE/nvim/lua/config/local.lua"

echo "==> Copying Windows installer scripts..."
cp "$REPO_ROOT/windows-offline/install-windows.bat" "$STAGE/"
cp "$REPO_ROOT/windows-offline/install-windows.ps1" "$STAGE/"
if [ -f "$REPO_ROOT/docs/cheatsheet.html" ]; then
  cp "$REPO_ROOT/docs/cheatsheet.html" "$STAGE/cheatsheet.html"
fi

MANIFEST="$STAGE/MANIFEST.txt"
{
  echo "Neovim Windows Offline Bundle"
  echo "Built UTC: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "Source commit: $(git -C "$REPO_ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)"
  echo ""
  echo "Bundled Plugins:"
} > "$MANIFEST"

echo "==> Cloning lazy.nvim (branch: stable)..."
git clone --depth 1 --branch stable --quiet https://github.com/folke/lazy.nvim.git "$STAGE/plugins/start/lazy.nvim"
LAZY_SHA="$(git -C "$STAGE/plugins/start/lazy.nvim" rev-parse --short HEAD)"
echo "  start/lazy.nvim -> folke/lazy.nvim (stable @ $LAZY_SHA)" >> "$MANIFEST"
rm -rf "$STAGE/plugins/start/lazy.nvim/.git"

echo "==> Parsing plugin specs from lazy.lua..."
PLUGIN_LIST="$(python3 - "$LAZY_LUA" <<'PY'
import re, sys

text = open(sys.argv[1], encoding="utf-8").read()
# Match plugin("owner/repo") or plugin("owner/repo", { ... })
pattern = re.compile(r'plugin\(\s*"([^"]+)"(?:\s*,\s*\{([^}]*)\})?\s*\)', re.DOTALL)
seen = set()
for m in pattern.finditer(text):
    repo = m.group(1)
    opts = m.group(2) or ""
    name_m = re.search(r'name\s*=\s*"([^"]+)"', opts)
    branch_m = re.search(r'branch\s*=\s*"([^"]+)"', opts)
    name = name_m.group(1) if name_m else repo.split("/")[-1]
    branch = branch_m.group(1) if branch_m else ""
    if name in seen:
        continue
    seen.add(name)
    print(f"{repo}\t{name}\t{branch}")
PY
)"

COUNT=0
while IFS=$'\t' read -r repo name branch; do
  [ -z "$repo" ] && continue
  dest="$STAGE/plugins/opt/$name"
  if [ -n "$branch" ]; then
    echo "  -> $repo ($branch) as $name"
    git clone --depth 1 --branch "$branch" --quiet "https://github.com/$repo.git" "$dest"
  else
    echo "  -> $repo (default) as $name"
    git clone --depth 1 --quiet "https://github.com/$repo.git" "$dest"
  fi
  sha="$(git -C "$dest" rev-parse --short HEAD)"
  echo "  opt/$name -> $repo (${branch:-default} @ $sha)" >> "$MANIFEST"
  rm -rf "$dest/.git"
  COUNT=$((COUNT + 1))
done <<< "$PLUGIN_LIST"

echo "==> Cloned lazy.nvim + $COUNT plugins. Creating zip..."
python3 - "$STAGE" "$OUT_ZIP" <<'PY'
import os, sys, zipfile

stage = sys.argv[1]
out_zip = sys.argv[2]
with zipfile.ZipFile(out_zip, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=6) as zf:
    for root, _, files in os.walk(stage):
        for fname in sorted(files):
            full = os.path.join(root, fname)
            rel = os.path.relpath(full, os.path.dirname(stage))
            zf.write(full, rel)
print(f"Created {out_zip} ({os.path.getsize(out_zip) / (1024*1024):.2f} MiB)")
PY
