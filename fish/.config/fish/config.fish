# Trial port of zsh/.zshrc. zsh stays the login shell; start this with `fish`.
# Not ported: the Ghostty tmux auto-start (lives in .zshrc) and the `nvm` command
# (a bash function). Node still comes from nvm's folder, see below.

# Login shells only: a fish started from zsh or tmux already has brew on PATH.
if status is-login
    /opt/homebrew/bin/brew shellenv | source
end

# fish_add_path skips entries already on PATH, like zsh's typeset -U.
fish_add_path -m $HOME/.local/bin
fish_add_path -m /opt/homebrew/opt/openjdk@17/bin
fish_add_path -m (go env GOPATH)/bin
fish_add_path -m /opt/homebrew/opt/python@3.11/libexec/bin

# Same trick as .zshrc: newest installed Node that matches nvm's default alias
# (a major like "24") goes on PATH. `nvm use` does not work in fish.
set -l nvm_default (cat $HOME/.nvm/alias/default 2>/dev/null)
set -l nvm_match $HOME/.nvm/versions/node/v$nvm_default*
if set -q nvm_match[1]
    fish_add_path -m (printf '%s\n' $nvm_match | sort -V | tail -1)/bin
end

set -gx EDITOR nvim
set -gx JAVA_HOME /opt/homebrew/opt/openjdk@17

if status is-interactive
    set -g fish_greeting

    # conda's own fish hook. Like the zsh setup, no base env is activated.
    test -f /opt/homebrew/Caskroom/miniconda/base/etc/fish/conf.d/conda.fish
    and source /opt/homebrew/Caskroom/miniconda/base/etc/fish/conf.d/conda.fish

    alias ls "eza --icons --group-directories-first"
    alias ll "eza -l --icons --group-directories-first --git"
    alias la "eza -la --icons --group-directories-first --git"
    alias lt "eza --tree --icons --level=2"
    alias claude "claude --dangerously-skip-permissions"

    # Abbreviations expand when you press space, so history keeps the full command.
    # These stand in for the Oh My Zsh git plugin; add more with `abbr --add`.
    abbr -a k kubectl
    abbr -a g git
    abbr -a gst git status
    abbr -a ga git add
    abbr -a gaa git add --all
    abbr -a gc git commit
    abbr -a gcm git commit -m
    abbr -a gco git checkout
    abbr -a gsw git switch
    abbr -a gd git diff
    abbr -a gl git pull
    abbr -a gp git push
    abbr -a glog git log --oneline --decorate --graph

    zoxide init fish | source
    fzf --fish | source
    # Catppuccin Mocha. bg:-1 keeps Ghostty's own background.
    set -gx FZF_DEFAULT_OPTS "\
--color=bg+:#313244,bg:-1,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
--color=selected-bg:#45475a,border:#6c7086,label:#cdd6f4"

    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
    set -gx MANROFFOPT -c

    starship init fish | source

    # Machine-local secrets. Untracked on purpose.
    test -f ~/.config/fish/local.fish; and source ~/.config/fish/local.fish
end
