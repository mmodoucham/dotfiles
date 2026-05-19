#!/usr/bin/env bash
# tmux-sessionizer: fuzzy-find a project directory and create/attach a tmux session for it.

PROJECT_DIRS=(
    "$HOME/Documents/Roasberry"
    "$HOME/Documents/projects"
    "$HOME/dotfiles-public"
)

# Collect directories (depth 2) from project roots, plus the roots themselves
selected=$(
    (
        for dir in "${PROJECT_DIRS[@]}"; do
            [[ -d "$dir" ]] && echo "$dir"
            [[ -d "$dir" ]] && find "$dir" -mindepth 1 -maxdepth 2 -type d -not -path '*/node_modules/*' -not -path '*/.git/*' -not -path '*/vendor/*' 2>/dev/null
        done
    ) | sort -u | fzf --prompt="  Project > " --height=100% --layout=reverse --border=rounded
)

[[ -z "$selected" ]] && exit 0

# Session name from directory (replace dots with underscores, tmux doesn't like dots)
session_name=$(basename "$selected" | tr '.' '_')

# Create session if it doesn't exist
if ! tmux has-session -t="$session_name" 2>/dev/null; then
    tmux new-session -ds "$session_name" -c "$selected"
fi

# Attach or switch
if [[ -z "$TMUX" ]]; then
    tmux attach-session -t "$session_name"
else
    tmux switch-client -t "$session_name"
fi
