---
description: Scaffold a new project directory with sensible defaults and an .envrc.
argument-hint: <project-name> [language]
---

Scaffold a new project called **$1** (language: **${2:-auto-detect from name or ask}**).

Steps:

1. Create `~/code/$1` (or the path the user prefers — ask if `~/code` is wrong).
2. `git init -b main` and add a minimal `.gitignore` appropriate for the language.
3. Drop an `.envrc` with `layout <lang-specific>` if direnv + a layout applies
   (e.g. `layout python` for Python, `use flake` if there's a `flake.nix`,
   otherwise a bare `export PROJECT_ROOT=$PWD`). Suggest `direnv allow` after.
4. Add a minimal `README.md` with a title and a placeholder description.
5. Open the new directory in the user's editor (nvim) at the end, unless told otherwise.

Skip any step that doesn't apply. Confirm the target path before creating anything.
