# tmux panes inherit an already-extended PATH and then run this file again; -U drops
# the repeats so each entry appears once.
typeset -U path PATH

# Runs first so the Ghostty shell that only exists to exec tmux doesn't load anything
# below. tmux and cbonsai come from brew shellenv in ~/.zprofile, which runs earlier.
# Auto-start tmux in Ghostty. First window creates the persistent "main" session;
# later windows join it as a grouped session (own current-window, shared panes) so
# each screen can browse a different tmux window. destroy-unattached is scoped to
# the grouped session only, so closing that window cleans it up but "main" survives.
# cmux also reports TERM_PROGRAM=ghostty; skip it there since its workspaces replace tmux.
if [ -z "$TMUX" ] && [ -z "$CMUX_WORKSPACE_ID" ] && [ "$TERM_PROGRAM" = "ghostty" ]; then
  if tmux has-session -t main 2>/dev/null; then
    exec tmux new-session -t main \; set-option destroy-unattached on
  else
    cbonsai -l -t 0.02 -L 50 -M 8 -c "&,%,*" -m "welcome back, tijn"
    exec tmux new-session -s main
  fi
fi

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME=""  # prompt is drawn by starship, see bottom of file

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
# zsh-syntax-highlighting must stay last: it wraps the line editor after every
# other plugin has registered its widgets.
plugins=(git zsh-autosuggestions zsh-syntax-highlighting)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
export EDITOR='nvim'

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
alias k="kubectl"

# eza in place of ls. --group-directories-first keeps folders on top like Finder.
alias ls="eza --icons --group-directories-first"
alias ll="eza -l --icons --group-directories-first --git"
alias la="eza -la --icons --group-directories-first --git"
alias lt="eza --tree --icons --level=2"

# Usage: addalias <name> <command>
addalias() { echo "alias $1=\"$2\"" >> ~/.zshrc && source ~/.zshrc; }



# conda without `conda init`'s hook, which starts Python on every shell (~0.35s).
# ~/.condarc has auto_activate_base: false, so the hook did nothing at startup anyway;
# conda.sh still provides `conda activate`. Re-running `conda init` re-adds the slow block.
[ -f /opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh ] && \
  . /opt/homebrew/Caskroom/miniconda/base/etc/profile.d/conda.sh

# Default python/python3 -> Homebrew 3.11 (when no conda env is active)
export PATH="/opt/homebrew/opt/python@3.11/libexec/bin:$PATH"

export PATH="$(go env GOPATH)/bin:$PATH"

# nvm with --no-use: switching to the default Node is what costs ~0.55s. Instead the
# newest installed version matching the default alias (a major like "24") goes on PATH
# directly, so node is there for nvim's LSPs too. An alias like lts/* matches nothing
# here; then run `nvm use` by hand.
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" --no-use
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"
_nvm_default=($NVM_DIR/versions/node/v$(<$NVM_DIR/alias/default)*(Nn))
(( $#_nvm_default )) && path=(${_nvm_default[-1]}/bin $path)
unset _nvm_default
export JAVA_HOME=/opt/homebrew/opt/openjdk@17
export PATH="$JAVA_HOME/bin:$PATH"


alias claude="claude --dangerously-skip-permissions"
export PATH="$HOME/.local/bin:$PATH"

eval "$(zoxide init zsh)"

# fzf: Ctrl-R fuzzy history, Ctrl-T file picker, Alt-C cd into a folder. Also what
# zoxide's `zi` uses for its picker.
source <(fzf --zsh)
# Catppuccin Mocha. bg:-1 keeps Ghostty's own background instead of painting base over it.
export FZF_DEFAULT_OPTS=" \
--color=bg+:#313244,bg:-1,spinner:#f5e0dc,hl:#f38ba8 \
--color=fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#f5e0dc \
--color=marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8 \
--color=selected-bg:#45475a,border:#6c7086,label:#cdd6f4"

# Man pages through bat, so they get the same theme. col strips man's backspace bold.
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export MANROFFOPT="-c"

# Starship prompt. Must run after conda, zoxide and the tmux exec block above.
eval "$(starship init zsh)"

# Machine-local secrets (API tokens) and overrides. Untracked on purpose.
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
