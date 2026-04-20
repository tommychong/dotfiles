# ~/.zshrc — interactive shells only.

# ---- zinit bootstrap -------------------------------------------------------
ZINIT_HOME="${XDG_DATA_HOME:-$HOME/.local/share}/zinit/zinit.git"
if [[ ! -d $ZINIT_HOME ]]; then
  mkdir -p "$(dirname $ZINIT_HOME)"
  git clone --depth=1 https://github.com/zdharma-continuum/zinit.git "$ZINIT_HOME"
fi
source "$ZINIT_HOME/zinit.zsh"

# ---- history ---------------------------------------------------------------
HISTFILE="${XDG_STATE_HOME:-$HOME/.local/state}/zsh/history"
mkdir -p "$(dirname $HISTFILE)"
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS \
       HIST_VERIFY EXTENDED_HISTORY INC_APPEND_HISTORY

# ---- options ---------------------------------------------------------------
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS PUSHD_SILENT
setopt INTERACTIVE_COMMENTS CORRECT NO_BEEP
setopt COMPLETE_IN_WORD ALWAYS_TO_END

# ---- completion ------------------------------------------------------------
autoload -Uz compinit
# Use a single compdump per zsh version; refresh once a day for speed.
_comp_dump="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-$ZSH_VERSION"
mkdir -p "$(dirname $_comp_dump)"
if [[ -n $_comp_dump(#qN.mh+24) ]]; then
  compinit -d "$_comp_dump"
else
  compinit -C -d "$_comp_dump"
fi
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# ---- plugins ---------------------------------------------------------------
# oh-my-zsh git helpers (just the lib + git plugin — not the full framework)
zinit snippet OMZL::git.zsh
zinit snippet OMZP::git

# Fast syntax highlighting, autosuggestions, completions, fzf-tab
zinit wait lucid light-mode for \
  atinit"zicompinit; zicdreplay" \
      zdharma-continuum/fast-syntax-highlighting \
  atload"_zsh_autosuggest_start" \
      zsh-users/zsh-autosuggestions \
  blockf atpull'zinit creinstall -q .' \
      zsh-users/zsh-completions \
      Aloxaf/fzf-tab

# ---- prompt ----------------------------------------------------------------
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi

# ---- tool integrations -----------------------------------------------------
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh --cmd cd)"
command -v direnv >/dev/null 2>&1 && eval "$(direnv hook zsh)"
command -v fzf    >/dev/null 2>&1 && source <(fzf --zsh 2>/dev/null) || true

if command -v fzf >/dev/null 2>&1; then
  export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border --info=inline"
  if command -v fd >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
    export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
    export FZF_ALT_C_COMMAND='fd --type d --strip-cwd-prefix --hidden --follow --exclude .git'
  elif command -v rg >/dev/null 2>&1; then
    export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git"'
  fi
fi

# bat as a nicer cat
if command -v bat >/dev/null 2>&1; then
  export BAT_THEME="ansi"
fi

# ---- aliases ---------------------------------------------------------------
# ls / eza
if command -v eza >/dev/null 2>&1; then
  alias ls='eza --group-directories-first'
  alias l='eza -lh --git --group-directories-first'
  alias ll='eza -lah --git --group-directories-first'
  alias tree='eza --tree'
else
  # GNU vs BSD ls
  if ls --color=auto >/dev/null 2>&1; then
    alias ls='ls --color=auto -Fh'
  else
    alias ls='ls -GFh'
  fi
  alias ll='ls -lah'
fi

command -v bat >/dev/null 2>&1 && alias cat='bat --paging=never'
alias grep='grep --color=auto'
alias cls='clear && ls'

# Editor
alias v='nvim'
alias vim='nvim'

# Config shortcuts
alias ez='$EDITOR ~/.zshrc'
alias sz='source ~/.zshrc'
alias ev='$EDITOR ~/.config/nvim/init.lua'

# Git (preserving muscle memory from old config)
alias gs='git status'
alias gg='git grep'
alias ga='git add'
alias gap='git add -p'
alias gc='git commit -v'
alias gca='git commit -v --amend'
alias gco='git checkout'
alias gsw='git switch'
alias gd='git diff'
alias gdc='git diff --cached'
alias gdh='git diff HEAD^'
alias gl='git log --oneline --graph --decorate -20'
alias gll='git log --oneline --graph --decorate --all'
alias gp='git push'
alias gpl='git pull'
alias gfind='git ls-files'
alias gsu='git submodule update --init --recursive'
alias gbr='git branch'
alias gst='git stash'

# Quick misc
alias ppj='python3 -m json.tool'
alias serve='python3 -m http.server'
alias myip='curl -s https://ifconfig.me; echo'
alias path='printf "%s\n" $path'
alias reload='exec zsh'

# macOS-specific
if [[ $OSTYPE == darwin* ]]; then
  alias o='open'
  alias flush-dns='sudo dscacheutil -flushcache; sudo killall -HUP mDNSResponder'
fi

# ---- AI workflow helpers ---------------------------------------------------
# `cc` → claude, with common flags. Append args as needed (e.g. `cc -p "..."`).
if command -v claude >/dev/null 2>&1; then
  alias cc='claude'
fi
command -v codex >/dev/null 2>&1 && alias cx='codex'

# mkcd — make dir and enter it
mkcd() { mkdir -p "$1" && cd "$1"; }

# Copy the tree of the current repo (or cwd) to clipboard for pasting into chat.
# Usage: ctxtree [path]
ctxtree() {
  local target="${1:-.}"
  local out
  if command -v eza >/dev/null 2>&1; then
    out=$(eza --tree --git-ignore --level=4 "$target")
  else
    out=$(find "$target" -type f -not -path '*/\.git/*' | head -200)
  fi
  if command -v pbcopy >/dev/null 2>&1; then
    printf '%s\n' "$out" | pbcopy
    echo "Copied tree of $target to clipboard."
  elif command -v wl-copy >/dev/null 2>&1; then
    printf '%s\n' "$out" | wl-copy
  else
    printf '%s\n' "$out"
  fi
}

# Run a command and copy combined output to clipboard (handy for pasting errors).
# Usage: clipcmd <cmd...>
clipcmd() {
  local output
  output=$("$@" 2>&1)
  local status=$?
  if command -v pbcopy >/dev/null 2>&1; then
    printf '%s\n' "$output" | pbcopy
  elif command -v wl-copy >/dev/null 2>&1; then
    printf '%s\n' "$output" | wl-copy
  fi
  printf '%s\n' "$output"
  return $status
}

# Load secrets/env for a session without leaking them into history.
# Usage: loadenv ~/.secrets/openai.env
loadenv() {
  [[ -f "$1" ]] || { echo "no such file: $1" >&2; return 1; }
  set -a
  source "$1"
  set +a
}

# ---- key bindings ----------------------------------------------------------
bindkey -e                          # emacs keys; flip to `bindkey -v` if you prefer vi
bindkey '^[[A' history-search-backward
bindkey '^[[B' history-search-forward
bindkey '^R'   fzf-history-widget 2>/dev/null

# ---- local override --------------------------------------------------------
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
