#!/usr/bin/env bash
# Minimal Claude Code status line. Reads the JSON payload on stdin and prints
# a compact one-liner: [model] cwd-basename  git:branch±dirty

input=$(cat)
model=$(printf '%s' "$input" | jq -r '.model.display_name // .model.id // "claude"' 2>/dev/null)
cwd=$(printf   '%s' "$input" | jq -r '.workspace.current_dir // .cwd // "."'           2>/dev/null)

dir=$(basename "$cwd")

branch=""
if git -C "$cwd" rev-parse --git-dir >/dev/null 2>&1; then
    branch=$(git -C "$cwd" branch --show-current 2>/dev/null)
    if [ -n "$(git -C "$cwd" status --porcelain 2>/dev/null)" ]; then
        branch="${branch}*"
    fi
fi

# ANSI: bold cyan model · white dir · magenta branch
printf '\033[1;36m[%s]\033[0m \033[0;37m%s\033[0m' "$model" "$dir"
[ -n "$branch" ] && printf '  \033[0;35m\ue0a0 %s\033[0m' "$branch"
