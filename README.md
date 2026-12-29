# dotfiles

Personal macOS config, managed with [GNU Stow](https://www.gnu.org/software/stow/).
Each top-level directory is a package whose layout mirrors its destination, so a
file's path here states where it lands — no install script decides that.

| package | destination | what |
|---|---|---|
| `nvim` | `~/.config/nvim` | Neovim, kickstart-derived |
| `ghostty` | `~/.config/ghostty` | terminal |
| `tmux` | `~/.tmux.conf` | multiplexer |
| `sketchybar` | `~/.config/sketchybar` | menu bar |
| `aerospace` | `~/.aerospace.toml`, `~/.config/aerospace/` | tiling window manager, workspace-change hook |
| `borders` | `~/.config/borders` | JankyBorders window borders; AeroSpace starts it at login |
| `starship` | `~/.config/starship.toml` | shell prompt |
| `zsh` | `~/.zshrc` | login shell; starts tmux in Ghostty |
| `fish` | `~/.config/fish` | shell inside tmux panes |
| `bat` | `~/.config/bat` | `cat`/man pager theme, also used by delta |
| `git` | `~/.config/git/config` | delta as git pager; identities stay in untracked `~/.gitconfig` |
| `btop` | `~/.config/btop` | system monitor; btop rewrites `btop.conf` on exit, so changed settings show up as diffs |
| `lazygit` | `~/Library/Application Support/lazygit` | lazygit theme (its macOS config dir) |
| `claude` | `~/.claude/hooks` | Claude Code hook scripts, plus `settings-hooks.json`, the `hooks` block for `~/.claude/settings.json` |

## Install

```sh
git clone git@github.com:tijnschutte/dotfiles.git
cd dotfiles
brew bundle   # everything in Brewfile
stow -t ~ nvim ghostty tmux sketchybar aerospace borders starship zsh fish bat git btop lazygit claude
./macos.sh    # Dock, menu bar, Spaces settings; log out after
```

Stow symlinks rather than copies, so **the clone location is permanent** — moving
the repo breaks every link. Re-run `stow` from the new path to repair.

Individual packages work on their own: `stow -t ~ nvim`.

`zsh/.zshrc` expects Oh My Zsh plus two custom plugins, which are git clones
rather than stowed files:

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
git clone https://github.com/zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
git clone https://github.com/zsh-users/zsh-syntax-highlighting ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
```

`tmux/.tmux.conf` loads its plugins through tpm. Clone it, then press
`Ctrl+b` `I` inside tmux to install them:

```sh
git clone https://github.com/tmux-plugins/tpm ~/.tmux/plugins/tpm
```

Secrets (API tokens) go in `~/.zshrc.local`, which `.zshrc` sources if present
and which is never committed. fish does not read that file: tmux panes get theirs
from `~/.config/fish/local.fish`, one `set -gx NAME value` per line. Make both
readable by you only: `chmod 600`.

## Notes

Neovim 0.12+ — the config uses APIs that replaced `vim.lsp.with`.

`sketchybar` and `aerospace` are one system, not two independent configs. The
event name `aerospace_workspace_change_$N` is declared in `sketchybarrc`, fired
from `.config/aerospace/on-workspace-change.sh` and `after-move.sh`, and consumed
by `plugins/aerospace.sh`; nothing enforces that contract, so renaming it in one
file fails silently in the other. Every call into the `aerospace` CLI, from either
package, goes through `aero` in `plugins/aerospace_cli.sh`: the CLI has no timeout,
and a call made from inside one of AeroSpace's own events can wait on the server
forever. Stow both packages; the hook script sources the helper by path.

Ghostty is set to `JetBrainsMono Nerd Font Mono`. The patched build matters:
without it the Nerd Font icon range resolves through a fallback face with
unrelated metrics.

`borders` is started by `.aerospace.toml` at login and reads `bordersrc`.
After editing it, run `~/.config/borders/bordersrc` to apply the change live.

`~/.claude/settings.json` is a real file, not a symlink. Claude Code rewrites it,
and a symlinked settings file has had reported bugs (failed writes through
relative symlinks, ignored deny rules). After `stow -t ~ claude`, copy the hooks
into it:

```sh
[ -f ~/.claude/settings.json ] || echo '{}' > ~/.claude/settings.json
jq --slurpfile h ~/.claude/hooks/settings-hooks.json '.hooks = $h[0]' \
  ~/.claude/settings.json > /tmp/settings.json && mv /tmp/settings.json ~/.claude/settings.json
```

This replaces the whole `hooks` block, so run it on a new Mac only. Hooks for one
machine or for work stay in `settings.json` and are left out of the tracked copy:
this repo is public. After you change a shared hook in `settings.json`, make the
same change in `settings-hooks.json` by hand.

Optional, for the nvim config's full feature set: `d2` (diagrams), `mmdc`
(mermaid). Mason installs the language servers and formatters on first start.

## Licence

MIT — see [LICENSE.md](LICENSE.md), which also records what derives from
[kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim).
