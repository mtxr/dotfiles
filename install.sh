#!/bin/sh
# First-time setup, run once after cloning to ~/.dotfiles. Safe to repeat.
# It only makes mise see this repo; `mise bootstrap` does the actual work.
set -eu

repo="$HOME/.dotfiles"
conf="${XDG_CONFIG_HOME:-$HOME/.config}/mise"

if [ "$(cd "$(dirname "$0")" && pwd -P)" != "$(cd "$repo" 2>/dev/null && pwd -P)" ]; then
  echo "❌ Clone this repository to $repo (dotfiles.toml uses that path)." >&2
  exit 1
fi

mkdir -p "$conf/conf.d"
ln -sfn "$repo/dotfiles.toml" "$conf/conf.d/00-dotfiles.toml"
# Linked before the first apply, so history saves the files it is about to replace.
ln -sfn "$repo/history.toml" "$conf/conf.d/01-history.toml"

if [ -e "$conf/config.local.toml" ]; then
  echo "✅ Keeping existing $conf/config.local.toml"
else
  cp "$repo/config.local.toml.example" "$conf/config.local.toml"
  echo "📝 Created $conf/config.local.toml: edit it before bootstrapping."
fi

echo "✅ Done. Next: mise bootstrap --dry-run, then mise bootstrap"
