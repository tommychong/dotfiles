# Claude Code project conventions

This is the user's dotfiles repo. When proposing changes:

- Keep configs lean and well-commented; prefer modern tools (zinit, lazy.nvim,
  starship, eza, fd, ripgrep, fzf, zoxide, bat, delta).
- Cross-platform support: macOS (Apple Silicon + Intel), Linux, WSL, plus
  remote SSH boxes that may lack Nerd Fonts.
- Stow package layout: each top-level dir under the repo root is a stow
  package whose contents mirror `$HOME`.
- Personal/secret settings (`~/.gitconfig.local`, `~/.zshrc.local`, API keys)
  must NOT be committed.
- Editor: Neovim is primary; `vim/.vimrc` is the SSH-fallback and stays
  minimal. Mirror keymaps where practical.
- Shell: zsh + zinit, no oh-my-zsh framework.

When you change a config, mention any required follow-up (e.g. `:Lazy sync`,
`tmux source-file`, restart shell).
