#!/bin/bash
# Make zsh the login shell; no-op if it already is. Uses sudo so it also works for
# users without a password (VMs, cloud images), where a plain `chsh` fails.
set -euo pipefail

user=$(id -un)
if command -v getent &>/dev/null; then
  current=$(getent passwd "$user" | cut -d: -f7)
else # macOS
  current=$(dscl . -read "/Users/$user" UserShell | awk '{print $2}')
fi
[[ $current == */zsh ]] && exit 0

zsh=$(command -v zsh)
echo "🔄 Changing login shell from $current to $zsh..."
sudo chsh -s "$zsh" "$user"
