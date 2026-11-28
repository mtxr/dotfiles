#!/bin/bash
# Build the "dotfiles" Nix profile from nix/flake.nix.
# Packages removed from the flake disappear from PATH on the next build.
# Triggered by the `nix-profile` task in dotfiles.toml, which only runs it when the
# flake or its lock changed.

if [[ ! -e /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh ]]; then
  echo "⚠️  Nix not found, skipping dotfiles profile"
  exit 0
fi
. /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
profiles="${XDG_STATE_HOME:-$HOME/.local/state}/nix/profiles"
mkdir -p "$profiles"
echo "🔄 Building Nix profile: dotfiles"
nix build --no-link --profile "$profiles/dotfiles" "path:$root/nix#default"
# Keep a week of generations for rollback; older ones become garbage for `nix store gc`.
nix profile wipe-history --profile "$profiles/dotfiles" --older-than 7d
echo "✅ Nix profile dotfiles is up to date!"
