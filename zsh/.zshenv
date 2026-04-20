# ~/.zshenv — sourced on every zsh invocation, keep it cheap.

# XDG base dirs
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"

# Sensible defaults
export EDITOR="nvim"
export VISUAL="nvim"
export PAGER="less"
export LESS="-FRX"
export LANG="${LANG:-en_US.UTF-8}"
export LC_ALL="${LC_ALL:-en_US.UTF-8}"

# Homebrew (Apple Silicon puts it at /opt/homebrew, Intel at /usr/local, Linux at /home/linuxbrew)
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
elif [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# Language toolchains (only prepend if the dir exists)
for dir in \
  "$HOME/.local/bin" \
  "$HOME/.cargo/bin" \
  "$HOME/go/bin" \
  "$HOME/.bun/bin"; do
  [[ -d $dir ]] && path=("$dir" $path)
done
export PATH

# Local overrides not checked in
[[ -f "$HOME/.zshenv.local" ]] && source "$HOME/.zshenv.local"
