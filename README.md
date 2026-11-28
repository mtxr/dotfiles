# Workstation Setup

Personal dotfiles, managed with [mise](https://mise.jdx.dev/) (`mise dotfiles` + `mise bootstrap`).
macOS and Linux.

## Layout

| Path | What |
| --- | --- |
| `dotfiles.toml` | Everything mise does: `[dotfiles]`, bootstrap hooks, tasks. Linked into `~/.config/mise/conf.d/` |
| `home/` | Static files. Symlinked into `~` one by one; `dot-foo` becomes `.foo` |
| `templates/` | Files that need values or per-OS logic ([Tera](https://mise.jdx.dev/templates.html)) |
| `scripts/` | Helper scripts called by hooks and tasks |
| `nix/` | Flake for the `dotfiles` Nix profile (CLIs, plus `mise` and `antidote`) |
| `install.sh` | First-time setup: links `dotfiles.toml`, creates the per-machine config |
| `config.local.toml.example` | Template for `~/.config/mise/config.local.toml` (per-machine answers) |

## Install

```bash
curl https://mise.run | sh && export PATH="$HOME/.local/bin:$PATH"
git clone https://github.com/mtxr/dotfiles ~/.dotfiles   # this path is required
~/.dotfiles/install.sh
$EDITOR ~/.config/mise/config.local.toml                 # name, email, editor, install_* flags
mise bootstrap
```

`mise bootstrap` installs Nix, applies the dotfiles, builds the Nix profile, sets zsh as the
login shell and installs the mise tools. Preview first with `mise bootstrap --dry-run`.
After `install.sh`, every `mise` command below works from any directory.
Open a new terminal afterwards.

## Day to day

```bash
mise dot status     # drift
mise dot diff       # what apply would change
mise dot apply      # apply dotfiles (also rebuilds the Nix profile if the flake changed)
mise bootstrap      # everything, safe to repeat
```

Static files are symlinks, so editing `~/.zsh/functions.zsh` edits this repo.
Rendered files (`.zshrc`, `.zshenv`, `.gitconfig`, `aliases.zsh`, `smart-editor`, the mise
config) are copies: edit the `.tera` in `templates/` and apply.

## Package managers

| Manager | Role |
| --- | --- |
| OS packages (Linux) | `zsh`, `git`, `curl` (`[bootstrap.packages]`) |
| Nix (`nix/flake.nix`) | `mise`, `antidote` + CLIs (`bat`, `rg`, `gh`, `starship`, …) |
| mise | runtimes (python, uv, node, rust, …) + `qj` |

Nix is installed by `scripts/install-nix.sh` (Determinate installer). Removing a package from
the flake, or a tool from the mise config, uninstalls it on the next `mise bootstrap`
(`mise prune` runs after the tools step).
Update pins: `nix flake update --flake nix`. Daily updates: `topgrade`.

## Machine-specific

- Answers the old chezmoi prompts asked for: `~/.config/mise/config.local.toml` (`[vars]`).
- Linux extras such as `gcc` for ruby: a `[bootstrap.packages]` entry in that same file.
- Local git settings: `~/.gitconfig.local` (included by `.gitconfig`, not tracked).
- React Native gems are opt-in: `mise run reactnative`.

## Uninstall

```bash
sh -c "$(curl -fsLS https://raw.githubusercontent.com/mtxr/dotfiles/main/uninstall)"
```

Add `--dry-run` to preview.

## License

MIT
