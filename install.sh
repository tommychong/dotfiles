#!/usr/bin/env bash
# Idempotent installer for these dotfiles.
#
# Usage:
#   ./install.sh                 # full install (deps + stow all packages)
#   ./install.sh --minimal       # stow only (no brew/apt, no plugin managers)
#   ./install.sh --packages ...  # stow specific packages, e.g. zsh vim tmux
#   ./install.sh --skip-deps     # skip the OS package install step

set -euo pipefail

# ---- colors ----------------------------------------------------------------
if [[ -t 1 ]]; then
    BOLD=$'\033[1m'; GREEN=$'\033[32m'; BLUE=$'\033[34m'
    YELLOW=$'\033[33m'; RED=$'\033[31m'; RESET=$'\033[0m'
else
    BOLD=""; GREEN=""; BLUE=""; YELLOW=""; RED=""; RESET=""
fi
say()  { printf "%s==>%s %s\n" "$BLUE" "$RESET" "$*"; }
ok()   { printf "%s\u2713%s  %s\n" "$GREEN" "$RESET" "$*"; }
warn() { printf "%s!  %s%s\n" "$YELLOW" "$*" "$RESET"; }
die()  { printf "%sx  %s%s\n" "$RED" "$*" "$RESET" >&2; exit 1; }

# ---- args ------------------------------------------------------------------
MINIMAL=0
SKIP_DEPS=0
PACKAGES=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --minimal)   MINIMAL=1; SKIP_DEPS=1; shift ;;
        --skip-deps) SKIP_DEPS=1; shift ;;
        --packages)  shift; while [[ $# -gt 0 && $1 != --* ]]; do PACKAGES+=("$1"); shift; done ;;
        -h|--help)
            sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) die "unknown arg: $1" ;;
    esac
done

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DOTFILES_DIR"

# ---- detect OS -------------------------------------------------------------
OS="unknown"
case "$(uname -s)" in
    Darwin) OS="macos" ;;
    Linux)
        if grep -qi microsoft /proc/version 2>/dev/null; then OS="wsl"
        else OS="linux"
        fi ;;
esac
say "Detected OS: ${BOLD}${OS}${RESET}"

# ---- default packages ------------------------------------------------------
if [[ ${#PACKAGES[@]} -eq 0 ]]; then
    PACKAGES=(zsh nvim vim tmux git starship claude)
fi

# ---- OS deps ---------------------------------------------------------------
install_macos_deps() {
    if ! command -v brew >/dev/null 2>&1; then
        say "Installing Homebrew"
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
    say "Running brew bundle"
    brew bundle --file="$DOTFILES_DIR/Brewfile"
}

install_linux_deps() {
    if command -v apt-get >/dev/null 2>&1; then
        say "Installing apt packages (sudo)"
        sudo apt-get update -y
        sudo apt-get install -y \
            zsh tmux git curl build-essential stow \
            ripgrep fd-find bat fzf jq direnv \
            python3 python3-pip
        # Debian ships `fd` as `fdfind` and `bat` as `batcat` — add shims.
        mkdir -p "$HOME/.local/bin"
        [[ -x /usr/bin/fdfind && ! -e "$HOME/.local/bin/fd"  ]] && ln -s /usr/bin/fdfind "$HOME/.local/bin/fd"
        [[ -x /usr/bin/batcat && ! -e "$HOME/.local/bin/bat" ]] && ln -s /usr/bin/batcat "$HOME/.local/bin/bat"
    elif command -v pacman >/dev/null 2>&1; then
        say "Installing pacman packages (sudo)"
        sudo pacman -Sy --needed --noconfirm \
            zsh tmux git curl base-devel stow \
            ripgrep fd bat fzf jq direnv \
            eza zoxide starship neovim python
    elif command -v dnf >/dev/null 2>&1; then
        say "Installing dnf packages (sudo)"
        sudo dnf install -y zsh tmux git curl stow ripgrep fd-find bat fzf jq direnv neovim
    else
        warn "No supported package manager found; install deps manually."
    fi

    # Neovim: apt's version is often too old for modern plugins. Prefer brew or PPA.
    if ! command -v nvim >/dev/null 2>&1; then
        if command -v brew >/dev/null 2>&1; then
            brew install neovim
        else
            warn "Install Neovim 0.10+ manually (apt's nvim is usually too old)."
        fi
    fi
}

if [[ $SKIP_DEPS -eq 0 ]]; then
    case "$OS" in
        macos)      install_macos_deps ;;
        linux|wsl)  install_linux_deps ;;
        *)          warn "Unknown OS; skipping deps." ;;
    esac
else
    say "Skipping OS deps"
fi

# ---- stow ------------------------------------------------------------------
if ! command -v stow >/dev/null 2>&1; then
    die "GNU stow not found. Install it (brew/apt/pacman) and re-run with --minimal."
fi

backup_conflicts() {
    local pkg="$1"
    local backup="$HOME/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)"
    # Dry-run stow to see what would conflict.
    local out
    if ! out=$(stow -n -v -d "$DOTFILES_DIR" -t "$HOME" "$pkg" 2>&1); then
        mkdir -p "$backup"
        # Lines like "* existing target is not a symlink: foo"
        while IFS= read -r line; do
            [[ $line == *"existing target is"* ]] || continue
            local target
            target=$(echo "$line" | sed -n 's/.*target[^:]*: //p')
            [[ -z $target ]] && continue
            if [[ -e "$HOME/$target" && ! -L "$HOME/$target" ]]; then
                say "Backing up $HOME/$target \u2192 $backup/"
                mkdir -p "$backup/$(dirname "$target")"
                mv "$HOME/$target" "$backup/$target"
            fi
        done <<< "$out"
    fi
}

for pkg in "${PACKAGES[@]}"; do
    [[ -d "$DOTFILES_DIR/$pkg" ]] || { warn "package '$pkg' not found, skipping"; continue; }
    say "Stowing ${BOLD}$pkg${RESET}"
    backup_conflicts "$pkg"
    stow -R -d "$DOTFILES_DIR" -t "$HOME" "$pkg"
    ok "stowed $pkg"
done

# ---- post-install ----------------------------------------------------------
if [[ $MINIMAL -eq 0 ]]; then
    # gitconfig.local template
    if [[ ! -f "$HOME/.gitconfig.local" ]]; then
        say "Seeding ~/.gitconfig.local (edit it and set user.name/user.email)"
        cp "$DOTFILES_DIR/git/.gitconfig.local.example" "$HOME/.gitconfig.local"
    fi

    # Claude Code CLI
    if command -v npm >/dev/null 2>&1 && ! command -v claude >/dev/null 2>&1; then
        say "Installing Claude Code CLI via npm"
        npm install -g @anthropic-ai/claude-code || warn "claude install failed; continue"
    fi

    # tmux plugin manager is optional; tmux config works without it.

    # Default shell
    if [[ "$SHELL" != *"zsh" ]] && command -v zsh >/dev/null 2>&1; then
        warn "Your login shell is $SHELL. Run: chsh -s $(command -v zsh)"
    fi
fi

ok "Done. Open a new shell (or run: exec zsh)."
if [[ $MINIMAL -eq 0 ]]; then
    cat <<'EOF'

Next steps:
  - Edit ~/.gitconfig.local with your name/email/signing key.
  - Launch nvim; lazy.nvim will bootstrap plugins automatically.
  - For the Claude Code CLI, `export ANTHROPIC_API_KEY=...` (or use
    a secret manager); the CodeCompanion nvim plugin reads the same var.
EOF
fi
