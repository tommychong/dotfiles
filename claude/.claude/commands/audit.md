---
description: Audit this dotfiles repo for stale plugins, deprecated patterns, and security smells.
---

Audit the dotfiles in this repo. Check:

1. **Plugin freshness** — scan `nvim/.config/nvim/lua/plugins/*.lua` and
   `vim/.vimrc` for plugins that have been deprecated, renamed, or abandoned
   (no commits in 2+ years). Flag replacements if a clearly-maintained
   successor exists.
2. **Shell config** — look at `zsh/.zshrc` and `zsh/.zshenv` for slow
   startup patterns, deprecated syntax, or redundant plugins already covered
   by zinit/zsh-autosuggestions/fast-syntax-highlighting.
3. **Git config** — verify the options in `git/.gitconfig` still exist in
   recent git (2.40+) and flag anything superseded.
4. **Secrets hygiene** — scan all tracked files for anything that looks like
   a committed secret, API key, personal email, or machine-specific path.
5. **Cross-platform breakage** — spot anything macOS-only that would fail
   silently on Linux/WSL (and vice versa).

Produce a short report grouped by severity (blocker / should-fix / nice-to-have).
Do NOT make changes — this is a read-only audit.
