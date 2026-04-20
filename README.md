# dotfiles

Personal config for zsh, Neovim (with a Vim fallback), tmux, git, starship,
and Claude Code. Organized as GNU stow packages, installed via `install.sh`.

## Layout

```
dotfiles/
├── zsh/           zinit-based .zshrc + .zshenv, modern tool integrations
├── nvim/          Neovim config (lazy.nvim, LSP, Treesitter, CodeCompanion)
├── vim/           Minimal Vim fallback for SSH/legacy boxes
├── tmux/          Modern tmux.conf with vim-tmux-navigator + fzf popups
├── git/           Modular .gitconfig (includes ~/.gitconfig.local) + global ignore
├── starship/      Prompt config
├── claude/        ~/.claude settings, statusline, CLAUDE.md, slash commands
├── Brewfile       macOS deps
└── install.sh     OS-aware, idempotent installer
```

Each top-level dir is a stow package whose contents mirror `$HOME`.
Running `stow <pkg>` from the repo root symlinks its files into place.

## Install

```bash
git clone https://github.com/tommychong/dotfiles ~/dotfiles
cd ~/dotfiles
./install.sh                  # full install
./install.sh --minimal        # symlinks only, no deps
./install.sh --packages zsh nvim
```

The installer:

1. Detects macOS / Linux / WSL and installs deps (`brew bundle` / apt / pacman).
2. Backs up any non-symlink conflicts into `~/.dotfiles_backup/<timestamp>/`.
3. Stows each selected package.
4. Seeds `~/.gitconfig.local` from the example template.
5. Installs the Claude Code CLI via `npm -g`.

## Post-install

- Edit `~/.gitconfig.local` and set `user.name`, `user.email`, and your
  signing key (SSH or GPG).
- `chsh -s "$(command -v zsh)"` if zsh isn't already your login shell.
- Open `nvim`; lazy.nvim bootstraps itself and installs plugins on first run.
- Export `ANTHROPIC_API_KEY` for Claude (CodeCompanion nvim + Claude Code CLI).
  Keep it out of `~/.zshrc` — use `~/.zshenv.local`, `direnv`, or a secret
  manager.

## Keymaps (highlights)

| Context | Keys | Action |
|---|---|---|
| Neovim | `<space>` | clear hlsearch (preserved from old vimrc) |
| Neovim | `<C-hjkl>` | window navigation (works across tmux with vim-tmux-navigator) |
| Neovim | `<S-j>` / `<S-k>` | half-page down / up (preserved from old vimrc) |
| Neovim | `<C-p>` / `<leader>ff` | Telescope find files |
| Neovim | `<leader>fg` | Telescope live grep |
| Neovim | `<C-n>` | file tree (nvim-tree) |
| Neovim | `<leader>ac` | CodeCompanion chat toggle |
| Neovim | `<leader>aC` | Claude Code CLI in a floating terminal |
| tmux | `C-a` | prefix (replaces `C-b`) |
| tmux | `prefix \|` / `prefix -` | vertical / horizontal split |
| tmux | `prefix S` | fzf session switcher (popup) |

## Local overrides (not committed)

| File | Purpose |
|---|---|
| `~/.zshenv.local` | env vars, paths, `ANTHROPIC_API_KEY`, etc. |
| `~/.zshrc.local`  | machine-specific aliases/functions |
| `~/.gitconfig.local` | `user.name`, `user.email`, signing key |
| `~/.tmux.local.conf` | host-specific tmux tweaks |

## Updating

```bash
cd ~/dotfiles
git pull
./install.sh --skip-deps      # re-stow after adding/removing files
```

Inside Neovim: `:Lazy sync` to update plugins, `:Mason` to manage LSPs.
