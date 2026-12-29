# What the configs in this repo need, nothing else. Install with: brew bundle
tap "felixkratz/formulae", "https://github.com/FelixKratz/homebrew-formulae", trusted: true
tap "narugit/tap", "https://github.com/narugit/homebrew-tap", trusted: true
tap "nikitabobko/tap"

brew "stow"

# shell: zsh/.zshrc and fish/.config/fish
brew "fish"        # tmux panes run it, see tmux/.tmux.conf
brew "starship"
brew "eza"
brew "zoxide"
brew "fzf"
brew "go"          # .zshrc runs `go env GOPATH` on every shell
brew "python@3.11" # .zshrc puts it first on PATH
brew "tmux"
brew "cbonsai"     # .zshrc draws it before the first tmux session
brew "jq"          # Claude Code hooks in claude/

# nvim
brew "neovim"
brew "ripgrep"
brew "fd"
brew "tree-sitter-cli"
brew "lazygit"     # snacks <leader>gg
brew "markdownlint-cli" # nvim-lint, markdown files

# Catppuccin-themed CLI tools: bat/, git/ (delta), btop/
brew "bat"
brew "git-delta"
brew "btop"

# window manager and bar
cask "aerospace"
brew "felixkratz/formulae/sketchybar"
brew "felixkratz/formulae/borders"
brew "narugit/tap/smctemp" # sketchybar temperature item

# apps with config here
cask "ghostty"
cask "zed"
cask "raycast"     # config not tracked: export/import it from Raycast Settings > Advanced

# fonts: sketchybar uses Hack + app font, ghostty uses JetBrains Mono
cask "font-hack-nerd-font"
cask "font-jetbrains-mono-nerd-font"
cask "font-sketchybar-app-font"
