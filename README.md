# Workstation Setup

Personal dotfiles, managed with [mise](https://mise.jdx.dev/) (`mise dotfiles` + `mise bootstrap`).
macOS and Linux.

## Layout

| Path | What |
| --- | --- |
| `dotfiles.toml` | Everything mise does: `[dotfiles]`, bootstrap hooks, tasks. Linked into `~/.config/mise/conf.d/` |
| `history.toml` | Version history of the rendered files and the watcher service |
| `home/` | Static files. Symlinked into `~` one by one; `dot-foo` becomes `.foo` |
| `templates/` | Files that need values or per-OS logic ([Tera](https://mise.jdx.dev/templates.html)) |
| `scripts/` | Helper scripts called by hooks and tasks |
| `nix/` | Flake for the `dotfiles` Nix profile (CLIs and `antidote`) |
| `install.sh` | First-time setup: links `dotfiles.toml`, creates the per-machine config |
| `config.local.toml.example` | Template for `~/.config/mise/config.local.toml` (per-machine answers) |
| `.chezmoiversion` | Makes older chezmoi setups of this repo stop with an error instead of copying these files into `~` |

## Install

On a machine that already has dotfiles, read [Existing files](#existing-files) before
`mise bootstrap`.

```bash
sudo apt-get update && sudo apt-get install -y git curl  # Linux, if missing (use your package manager)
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

### Existing files

- Files from `home/` become symlinks. mise stops with an error where a regular file is in
  the way, until you pass `--force-dotfiles`.
- Rendered files (`.zshrc`, `.zshenv`, `.gitconfig`, `.zsh/aliases.zsh`,
  `.local/bin/smart-editor`, `.config/mise/config.toml`) **are overwritten**: mise asks in a
  terminal, but not with `-y` or without one. Tools listed only in your old mise config are
  then uninstalled by `mise prune`.

So after `install.sh`, back up and compare first:

```bash
# back up every file that would be replaced
(cd ~ && { (cd ~/.dotfiles/home && find . -type f | sed 's|^\./dot-|.|')
  printf '%s\n' .gitconfig .zshenv .zshrc .zsh/aliases.zsh .local/bin/smart-editor .config/mise/config.toml
} | while read -r f; do [ -e "$f" ] && echo "$f"; done | tar czf ~/dotfiles-backup.tgz -T -)

# compare: files that will be linked, then rendered files
(cd ~/.dotfiles/home && find . -type f | sed 's|^\./||' | while read -r f; do
  t="$HOME/$(echo "$f" | sed 's|^dot-|.|')"
  [ -e "$t" ] && ! cmp -s "$t" "$f" && diff -u "$t" "$f"
done)
mise dot diff

mise bootstrap --force-dotfiles
```

To go back: `mise dot unapply`, then `cd ~ && tar xzf ~/dotfiles-backup.tgz`.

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

## History

Rendered files are overwritten on apply, so `history.toml` tracks them and runs the
`history-watch` service. Versions are saved before and after each apply, and when a file is
edited in between. They stay on this machine.

```bash
mise dot history                  # saved versions
mise dot undo                     # reverse the latest operation
mise dot rollback ~/.zshrc        # previous version of one file
mise bootstrap services status    # is the watcher running?
```

A new template needs an entry in both `dotfiles.toml` and `history.toml`.

## Package managers

| Manager | Role |
| --- | --- |
| OS packages (Linux) | `zsh`, `git`, `curl` (`[bootstrap.packages]`) |
| [mise.run](https://mise.run) installer | `mise` itself, in `~/.local/bin`; updates itself (`self_update.auto`) |
| Nix (`nix/flake.nix`) | `antidote` + CLIs (`bat`, `rg`, `gh`, `starship`, …) |
| mise | runtimes (python, uv, node, rust, …) + `qj` |

Nix is installed by `scripts/install-nix.sh` (Determinate installer). Removing a package from
the flake, or a tool from the mise config, uninstalls it on the next `mise bootstrap`
(`mise prune` runs after the tools step).
Update pins: `nix flake update --flake nix`. Daily updates: `topgrade`.

## Secret scanning

`.gitconfig` runs [betterleaks](https://github.com/betterleaks/betterleaks) before every
commit and push, **in every repository**, next to the repository's own hooks
(`~/.local/bin/git-leak-guard`). It needs git 2.54 or newer (the Nix profile has it); older
versions skip it silently. It finds secrets, not personal or company data, so still read the
diff.

```bash
git config hook.leak-commit.enabled false   # off in one repository (and hook.leak-push)
git commit --no-verify                      # skip once
```

For a false positive, add a `betterleaks:allow` comment on that line.

## Machine-specific

- Per-machine values (name, email, editor, `install_*`): `~/.config/mise/config.local.toml` (`[vars]`).
- Linux extras such as `gcc` for ruby: a `[bootstrap.packages]` entry in that same file.
- Local git settings: `~/.gitconfig.local` (included by `.gitconfig`, not tracked).
- React Native gems are opt-in: `mise run reactnative`.

## Uninstall

```bash
~/.dotfiles/uninstall --dry-run   # preview
~/.dotfiles/uninstall
```

It removes the watcher service and the deployed files, then deletes `~/.dotfiles` unless it
has uncommitted changes, stashes or unpushed commits. Without a clone at hand:

```bash
sh -c "$(curl -fsLS https://raw.githubusercontent.com/mtxr/dotfiles/main/uninstall)" uninstall --dry-run
```

(`uninstall` fills `$0`; without it the shell swallows `--dry-run`.)

## License

MIT
