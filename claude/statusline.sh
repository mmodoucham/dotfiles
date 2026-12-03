#!/bin/bash
# Claude Code status line (Catppuccin Macchiato, Nerd Font icons), two lines:
#
#   󰚩 Opus 5.5 │  dotfiles/linux │  linux-omarchy ●2 ↑1 ≡1 │ 󰜘 2h ago
#   ▰▰▰▱▱▱▱▱ 38% │ $1.24 · $1.77/h │ 󰔟 42m (claude 12m) │ +120 −30 │ 󰥔 14:05 │ v2.3.1
#
# Line 1, where: model (+ output style if not default) · folder · git branch
#   (changed files, ahead/behind, stashes) · time since the last commit.
# Line 2, session: context used · cost and cost per hour · session time
#   (and Claude's share) · lines added/removed · clock · Claude Code version.
# Parts with no data are left out. Linked to ~/.claude/statusline.sh; turned
# on in ~/.claude/settings.json by claude/install.sh.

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

line1=()
line2=()

# Model
model=$(get '.model.display_name')
style=$(get '.output_style.name')
if [ -n "$model" ]; then
    model_part="${MAUVE}󰚩 ${model}"
    [ -n "$style" ] && [ "$style" != "default" ] && model_part+=" ${SUBTLE}(${style})"
    line1+=("${model_part}${RESET}")
fi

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
    line1+=("${BLUE} ${dir}${RESET}")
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
    stashes=$(git -C "$cwd" --no-optional-locks stash list 2>/dev/null | wc -l)
    (( stashes > 0 )) && git_part+=" ${MAUVE}≡${stashes}"
    line1+=("${git_part}${RESET}")

    # Time since the last commit
    if last=$(git -C "$cwd" --no-optional-locks log -1 --format=%ct 2>/dev/null) && [ -n "$last" ]; then
        age=$(( $(date +%s) - last ))
        if (( age < 3600 )); then ago="$((age / 60))m"
        elif (( age < 86400 )); then ago="$((age / 3600))h"
        else ago="$((age / 86400))d"; fi
        line1+=("${SUBTLE}󰜘 ${ago} ago${RESET}")
    fi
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
    line2+=("${color}${bar} ${pct}%${RESET}")
fi

# Cost, and cost per hour once the session is 5+ minutes old
cost=$(get '.cost.total_cost_usd')
ms=$(get '.cost.total_duration_ms')
ms=${ms%.*}
if [ -n "$cost" ]; then
    cost_part="${YELLOW}$(printf '$%.2f' "$cost")"
    if [ -n "$ms" ] && (( ms >= 300000 )); then
        cost_part+=" ${SUBTLE}· $(awk -v c="$cost" -v ms="$ms" 'BEGIN { printf "$%.2f/h", c * 3600000 / ms }')"
    fi
    line2+=("${cost_part}${RESET}")
fi

# Session time, and how much of it Claude spent working (API time)
duration() {
    local mins=$(( $1 / 60000 ))
    if (( mins >= 60 )); then echo "$((mins / 60))h$((mins % 60))m"; else echo "${mins}m"; fi
}
if [ -n "$ms" ]; then
    time_part="${TEAL}󰔟 $(duration "$ms")"
    api=$(get '.cost.total_api_duration_ms')
    api=${api%.*}
    [ -n "$api" ] && (( api >= 60000 )) && time_part+=" ${SUBTLE}(claude $(duration "$api"))"
    line2+=("${time_part}${RESET}")
fi

# Lines changed this session
added=$(get '.cost.total_lines_added')
removed=$(get '.cost.total_lines_removed')
if [ -n "$added" ] && (( added + ${removed:-0} > 0 )); then
    line2+=("${GREEN}+${added}${RESET} ${RED}−${removed:-0}${RESET}")
fi

# Clock and Claude Code version
line2+=("${BLUE}󰥔 $(date +%H:%M)${RESET}")
version=$(get '.version')
[ -n "$version" ] && line2+=("${SUBTLE}v${version}${RESET}")

join() {
    local out="" p
    for p in "$@"; do
        [ -n "$out" ] && out+="$SEP"
        out+="$p"
    done
    printf '%s\n' "$out"
}
join "${line1[@]}"
join "${line2[@]}"
