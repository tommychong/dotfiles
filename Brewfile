# brew bundle --file=Brewfile
# Used by install.sh on macOS (and Linuxbrew if available).

# --- shell + prompt ---------------------------------------------------------
brew "zsh"
brew "starship"
brew "stow"

# --- core CLI ---------------------------------------------------------------
brew "git"
brew "git-delta"
brew "tmux"
brew "neovim"
brew "vim"

# --- modern unix ------------------------------------------------------------
brew "ripgrep"
brew "fd"
brew "fzf"
brew "bat"
brew "eza"
brew "zoxide"
brew "jq"
brew "yq"
brew "htop"
brew "tree"

# --- dev + env --------------------------------------------------------------
brew "direnv"
brew "gh"
brew "lazygit"

# --- lsp / formatters (also installed via mason in nvim, but handy on CLI) --
brew "ruff"
brew "prettier"
brew "shellcheck"

# --- AI ---------------------------------------------------------------------
# Claude Code (installed via npm below; keep note here)
# brew "codex"  # uncomment if/when available via brew

# --- npm-global (Claude Code + codex) ---------------------------------------
# Managed in install.sh: `npm install -g @anthropic-ai/claude-code`

# --- mac-only casks ---------------------------------------------------------
cask "ghostty" unless OS.linux?
cask "font-jetbrains-mono-nerd-font" unless OS.linux?
