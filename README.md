# Workstation Setup

Personal dotfiles, managed with [mise](https://mise.jdx.dev/) (`mise dotfiles` + `mise bootstrap`).
macOS and Linux.

## Layout

| Path | What |
| --- | --- |
| `mise.toml` | Everything mise does: `[dotfiles]`, bootstrap hooks, tasks |
| `home/` | Static files. Symlinked into `~` one by one; `dot-foo` becomes `.foo` |
| `templates/` | Files that need values or per-OS logic ([Tera](https://mise.jdx.dev/templates.html)) |
| `scripts/` | Helper scripts called by hooks and tasks |
| `nix/` | Flake for the `dotfiles` Nix profile (CLIs, plus `mise` and `antidote`) |
| `mise.local.toml` | Per-machine answers. Gitignored. Start from `mise.local.toml.example` |

## Install

```bash
curl https://mise.run | sh && export PATH="$HOME/.local/bin:$PATH"
git clone https://github.com/mtxr/dotfiles ~/.dotfiles && cd ~/.dotfiles
cp mise.local.toml.example mise.local.toml   # edit it: name, email, editor, install_* flags
mise trust && mise bootstrap
```

`mise bootstrap` installs Nix, applies the dotfiles, builds the Nix profile, sets zsh as the
login shell and installs the mise tools. Preview first with `mise bootstrap --dry-run`.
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

- Answers the old chezmoi prompts asked for: `mise.local.toml` (`[vars]`).
- Linux extras such as `gcc` for ruby: a `[bootstrap.packages]` entry in `mise.local.toml`.
- Local git settings: `~/.gitconfig.local` (included by `.gitconfig`, not tracked).
- React Native gems are opt-in: `mise run reactnative`.

## Uninstall

```bash
sh -c "$(curl -fsLS https://raw.githubusercontent.com/mtxr/dotfiles/main/uninstall)"
```

Add `--dry-run` to preview.

## License

MIT
