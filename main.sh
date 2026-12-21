#!/bin/bash
set -euo pipefail

profile=${1:-all}
case "$profile" in
  all|lean) ;;
  *) echo "Usage: main.sh [all|lean]" >&2; exit 1 ;;
esac

repo=https://raw.githubusercontent.com/konnorve/computer-setup/main
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Include Homebrew's default locations on Apple Silicon and Intel.
export PATH="$PATH:/opt/homebrew/bin:/usr/local/bin"
if ! command -v brew >/dev/null; then
  curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh -o "$tmp/brew.sh"
  /bin/bash "$tmp/brew.sh"
fi

curl -fsSL "$repo/$profile.Brewfile" -o "$tmp/Brewfile"
brew bundle --file="$tmp/Brewfile"

curl -fsSL "$repo/dock.sh" -o "$tmp/dock.sh"
bash "$tmp/dock.sh"

miniforge="$HOME/miniforge3"
if [[ ! -x "$miniforge/bin/conda" ]]; then
  installer="Miniforge3-MacOSX-$(uname -m).sh"
  curl -fsSL "https://github.com/conda-forge/miniforge/releases/latest/download/$installer" -o "$tmp/miniforge.sh"
  bash "$tmp/miniforge.sh" -b -p "$miniforge"
fi

"$miniforge/bin/conda" init zsh bash
if [[ ! -d "$miniforge/envs/analysis" ]]; then
  curl -fsSL "$repo/analysis.yaml" -o "$tmp/analysis.yaml"
  "$miniforge/bin/mamba" create -y --file "$tmp/analysis.yaml" --prefix "$miniforge/envs/analysis"
fi

echo "Open a new terminal and run: conda activate analysis"
