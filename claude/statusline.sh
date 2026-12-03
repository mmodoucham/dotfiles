#!/bin/bash
# Claude Code status line (Catppuccin Macchiato, Nerd Font icons).
#
#   󰚩 Opus 5.5 │  dotfiles │  linux-omarchy ●2 ↑1 │ ▰▰▰▱▱▱▱▱ 38% │ $1.24 │ 󰔟 42m │ +120 −30
#
# model · folder · git branch (changed files, ahead/behind) · context used ·
# session cost · session time · lines added/removed. Parts with no data are
# left out. Linked to ~/.claude/statusline.sh; set in ~/.claude/settings.json.

input=$(cat)
get() { jq -r "$1 // empty" <<<"$input" 2>/dev/null; }

rgb() { printf '\033[38;2;%sm' "$1"; }
RESET=$'\033[0m'
BLUE=$(rgb "138;173;244")
MAUVE=$(rgb "198;160;246")
GREEN=$(rgb "166;218;149")
YELLOW=$(rgb "238;212;159")
PEACH=$(rgb "245;169;127")
RED=$(rgb "237;135;150")
TEAL=$(rgb "139;213;202")
SUBTLE=$(rgb "110;115;141")
SEP=" ${SUBTLE}│${RESET} "

parts=()

# Model
model=$(get '.model.display_name')
[ -n "$model" ] && parts+=("${MAUVE}󰚩 ${model}${RESET}")

# Folder (relative to the project when inside one)
cwd=$(get '.workspace.current_dir')
[ -n "$cwd" ] || cwd=$(get '.cwd')
project=$(get '.workspace.project_dir')
if [ -n "$cwd" ]; then
    if [ -n "$project" ] && [ "$cwd" != "$project" ] && [[ $cwd == "$project"/* ]]; then
        dir="$(basename "$project")/${cwd#"$project"/}"
    elif [ "$cwd" = "$HOME" ]; then
        dir="~"
    else
        dir=$(basename "$cwd")
    fi
    parts+=("${BLUE} ${dir}${RESET}")
fi

# Git: branch, changed files, ahead/behind
if [ -n "$cwd" ] && branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short -q HEAD 2>/dev/null ||
    git -C "$cwd" --no-optional-locks rev-parse --short HEAD 2>/dev/null); then
    git_part="${GREEN} ${branch}"
    changed=$(git -C "$cwd" --no-optional-locks status --porcelain 2>/dev/null | wc -l)
    (( changed > 0 )) && git_part+=" ${YELLOW}●${changed}"
    if counts=$(git -C "$cwd" --no-optional-locks rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null); then
        read -r behind ahead <<<"$counts"
        (( ahead > 0 )) && git_part+=" ${TEAL}↑${ahead}"
        (( behind > 0 )) && git_part+=" ${PEACH}↓${behind}"
    fi
    parts+=("${git_part}${RESET}")
fi

# Context window used
pct=$(get '.context_window.used_percentage')
if [ -z "$pct" ]; then
    used=$(get '.context_window.current_usage.input_tokens')
    size=$(get '.context_window.context_window_size')
    [ -n "$used" ] && [ -n "$size" ] && (( size > 0 )) && pct=$(( used * 100 / size ))
fi
if [ -n "$pct" ]; then
    pct=${pct%.*}
    if (( pct >= 80 )); then color=$RED; elif (( pct >= 50 )); then color=$YELLOW; else color=$GREEN; fi
    filled=$(( (pct + 6) / 12 )); (( filled > 8 )) && filled=8
    bar=""
    for ((i = 0; i < 8; i++)); do (( i < filled )) && bar+="▰" || bar+="▱"; done
    parts+=("${color}${bar} ${pct}%${RESET}")
fi

# Cost
cost=$(get '.cost.total_cost_usd')
if [ -n "$cost" ]; then
    cost_fmt=$(printf '$%.2f' "$cost")
    parts+=("${YELLOW}${cost_fmt}${RESET}")
fi

# Session time
ms=$(get '.cost.total_duration_ms')
if [ -n "$ms" ]; then
    mins=$(( ${ms%.*} / 60000 ))
    if (( mins >= 60 )); then t="$((mins / 60))h$((mins % 60))m"; else t="${mins}m"; fi
    parts+=("${TEAL}󰔟 ${t}${RESET}")
fi

# Lines changed this session
added=$(get '.cost.total_lines_added')
removed=$(get '.cost.total_lines_removed')
if [ -n "$added" ] && (( added + ${removed:-0} > 0 )); then
    parts+=("${GREEN}+${added}${RESET} ${RED}−${removed:-0}${RESET}")
fi

out=""
for p in "${parts[@]}"; do
    [ -n "$out" ] && out+="$SEP"
    out+="$p"
done
printf '%s\n' "$out"
