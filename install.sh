#!/bin/sh
set -eu

repo="Team-MaRo/dotfiles"

if command -v chezmoi >/dev/null 2>&1; then
  chezmoi=chezmoi
else
  bin_dir="$HOME/.local/bin"
  chezmoi="$bin_dir/chezmoi"
  if [ ! -x "$chezmoi" ]; then
    if command -v curl >/dev/null 2>&1; then
      sh -c "$(curl -fsSL https://get.chezmoi.io)" -- -b "$bin_dir"
    elif command -v wget >/dev/null 2>&1; then
      sh -c "$(wget -qO- https://get.chezmoi.io)" -- -b "$bin_dir"
    else
      echo "install.sh: curl or wget is required to install chezmoi" >&2
      exit 1
    fi
  fi
fi

# Piped through `curl | sh` there is no checkout next to $0, so chezmoi clones the repo itself.
script_dir=$(cd -- "$(dirname -- "$0")" 2>/dev/null && pwd -P || true)
if [ -n "$script_dir" ] && [ -f "$script_dir/.chezmoiroot" ]; then
  exec "$chezmoi" init --apply --source="$script_dir" "$@"
else
  exec "$chezmoi" init --apply "$repo" "$@"
fi
