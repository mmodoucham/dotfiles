#!/usr/bin/env bash
# Open a project in its editor and a stable tmux session.
set -euo pipefail

# GUI launchers may inherit only the system PATH. Existing entries retain priority.
export PATH="$PATH:$HOME/.local/bin:/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin"

usage() {
    echo 'Usage: project [--no-editor] [--no-attach] [--claude] [--] [path]'
}

fail() {
    printf 'project: %s\n' "$*" >&2
    exit 1
}

# Resolve the installed symlink so GUI handoffs can invoke this script directly.
SOURCE=${BASH_SOURCE[0]}
while [ -L "$SOURCE" ]; do
    SOURCE_DIR=$(cd -P -- "$(dirname -- "$SOURCE")" && pwd)
    SOURCE=$(readlink "$SOURCE")
    [[ "$SOURCE" = /* ]] || SOURCE="$SOURCE_DIR/$SOURCE"
done
SCRIPT=$(cd -P -- "$(dirname -- "$SOURCE")" && printf '%s/project.sh' "$PWD")

EDITOR_ENABLED=1
ATTACH=1
CLAUDE=0
PROJECT_PATH=''
while [ "$#" -gt 0 ]; do
    case "$1" in
        --no-editor) EDITOR_ENABLED=0 ;;
        --no-attach) ATTACH=0 ;;
        --claude) CLAUDE=1 ;;
        -h | --help)
            usage
            exit 0
            ;;
        --)
            shift
            break
            ;;
        -*) fail "Unknown option: $1" ;;
        *) break ;;
    esac
    shift
done
[ "$#" -le 1 ] || fail 'Expected at most one project path.'
PROJECT_PATH=${1:-}

# A .command file gives GUI callers a real terminal without typing into a
# focused app. The private handoff removes itself before executing the command.
case "${DOTFILES_OS:-$(uname -s)}" in
    Darwin | macos) PROJECT_OS=macos ;;
    *) PROJECT_OS=linux ;;
esac

# Run a handoff script in a new terminal window.
open_terminal() {
    if [ "$PROJECT_OS" = macos ]; then
        open -a Terminal "$1"
    else
        "${PROJECT_TERMINAL:-ghostty}" -e "$1" >/dev/null 2>&1 &
    fi
}

terminal_command() {
    local handoff_dir handoff
    if [ "$PROJECT_OS" = macos ]; then
        command -v open >/dev/null 2>&1 || fail 'A terminal is required; use --no-attach for a detached session.'
    else
        command -v "${PROJECT_TERMINAL:-ghostty}" >/dev/null 2>&1 || fail 'A terminal is required; set PROJECT_TERMINAL or use --no-attach.'
    fi
    handoff_dir=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-project.XXXXXX")
    handoff="$handoff_dir/project.command"
    {
        printf '#!/bin/bash\n'
        printf 'rm -f -- %q\nrmdir -- %q\n' "$handoff" "$handoff_dir"
        printf 'export PATH=%q\n' "$PATH"
        printf 'exec'
        printf ' %q' "$@"
        printf '\n'
    } >"$handoff"
    chmod 700 "$handoff"
    if ! open_terminal "$handoff"; then
        rm -f -- "$handoff"
        rmdir -- "$handoff_dir"
        fail 'Could not open a terminal.'
    fi
}

# Arch packages Zed as `zeditor`.
DEFAULT_EDITOR=zed
if ! command -v zed >/dev/null 2>&1 && command -v zeditor >/dev/null 2>&1; then
    DEFAULT_EDITOR=zeditor
fi

if [ -z "$PROJECT_PATH" ] && [ -z "${TMUX:-}" ] && [ ! -t 0 ]; then
    # Preserve explicit options and local configuration in the new terminal.
    handoff_args=(env "PROJECT_EDITOR=${PROJECT_EDITOR:-$DEFAULT_EDITOR}" "XDG_CONFIG_HOME=${XDG_CONFIG_HOME:-$HOME/.config}")
    if [ -n "${PROJECT_ROOTS_FILE:-}" ]; then
        handoff_args+=("PROJECT_ROOTS_FILE=$PROJECT_ROOTS_FILE")
    fi
    handoff_args+=("$SCRIPT")
    [ "$EDITOR_ENABLED" -eq 1 ] || handoff_args+=(--no-editor)
    [ "$ATTACH" -eq 1 ] || handoff_args+=(--no-attach)
    [ "$CLAUDE" -eq 0 ] || handoff_args+=(--claude)
    terminal_command "${handoff_args[@]}"
    exit 0
fi

project_roots() {
    local roots_file root
    roots_file=${PROJECT_ROOTS_FILE:-${XDG_CONFIG_HOME:-$HOME/.config}/projects/roots.local}
    if [ -f "$roots_file" ]; then
        while IFS= read -r root || [ -n "$root" ]; do
            case "$root" in
                '' | \#*) continue ;;
                '~') root="$HOME" ;;
                \~/*) root="$HOME/${root#\~/}" ;;
                /*) ;;
                *) fail "Project roots must be absolute or start with ~/: $root" ;;
            esac
            printf '%s\n' "$root"
        done <"$roots_file"
    elif [ -n "${PROJECT_ROOTS_FILE:-}" ]; then
        fail "Roots file does not exist: $roots_file"
    else
        printf '%s\n' "$HOME/Documents/Roasberry" "$HOME/Documents/projects" "$HOME/dotfiles-public"
    fi
}

if [ -z "$PROJECT_PATH" ]; then
    command -v fzf >/dev/null 2>&1 || fail 'Install fzf to choose a project, or pass a path.'
    roots=$(project_roots)
    candidates=$(
        while IFS= read -r root; do
            [ -d "$root" ] || continue
            find "$root" -maxdepth 2 \( -name .git -o -name node_modules -o -name vendor \) -prune -o -type d -print
        done <<<"$roots" | sort -u
    )
    [ -n "$candidates" ] || fail 'No project directories found. Configure projects/roots.local.'
    picker_status=0
    PROJECT_PATH=$(printf '%s\n' "$candidates" | fzf --prompt='Project > ' --height=100% --layout=reverse --border=rounded) || picker_status=$?
    case "$picker_status" in
        0) ;;
        1 | 130) exit 0 ;;
        *) fail "Project picker failed (exit $picker_status)." ;;
    esac
    [ -n "$PROJECT_PATH" ] || exit 0
fi

case "$PROJECT_PATH" in
    '~') PROJECT_PATH="$HOME" ;;
    \~/*) PROJECT_PATH="$HOME/${PROJECT_PATH#\~/}" ;;
esac
[ -d "$PROJECT_PATH" ] || fail "Directory does not exist: $PROJECT_PATH"
PROJECT_PATH=$(cd -P -- "$PROJECT_PATH" && pwd)
[[ "$PROJECT_PATH" != *$'\n'* ]] || fail 'Project paths cannot contain newlines.'
command -v tmux >/dev/null 2>&1 || fail 'Install tmux to open project sessions.'
EDITOR_COMMAND=${PROJECT_EDITOR:-$DEFAULT_EDITOR}
if [ "$EDITOR_ENABLED" -eq 1 ]; then
    command -v "$EDITOR_COMMAND" >/dev/null 2>&1 || fail "Editor not found: $EDITOR_COMMAND (set PROJECT_EDITOR to an executable)."
fi
if [ "$CLAUDE" -eq 1 ]; then
    CLAUDE_COMMAND=$(command -v claude) || fail 'Install Claude Code to use --claude.'
fi

session_base=$(basename -- "$PROJECT_PATH")
session_base=$(printf '%s' "$session_base" | tr -c '[:alnum:]_-' '_' | cut -c1-40)
if command -v sha256sum >/dev/null 2>&1; then
    session_hash=$(printf '%s' "$PROJECT_PATH" | sha256sum | cut -c1-16)
else
    session_hash=$(printf '%s' "$PROJECT_PATH" | shasum -a 256 | cut -c1-16)
fi
session="$session_base-$session_hash"
if ! tmux has-session -t "=$session" 2>/dev/null; then
    tmux new-session -d -s "$session" -c "$PROJECT_PATH"
fi
if [ "$CLAUDE" -eq 1 ]; then
    windows=$(tmux list-windows -t "=$session" -F '#{window_name}')
    if ! printf '%s\n' "$windows" | grep -Fxq claude; then
        printf -v claude_shell_command '%q' "$CLAUDE_COMMAND"
        tmux new-window -d -t "=$session:" -n claude -c "$PROJECT_PATH" "$claude_shell_command"
    fi
    tmux select-window -t "=$session:=claude"
fi
if [ "$EDITOR_ENABLED" -eq 1 ]; then
    "$EDITOR_COMMAND" "$PROJECT_PATH"
fi
if [ "$ATTACH" -eq 1 ]; then
    if [ -n "${TMUX:-}" ]; then
        tmux switch-client -t "=$session"
    elif [ -t 0 ]; then
        tmux attach-session -t "=$session"
    else
        terminal_command "$(command -v tmux)" attach-session -t "=$session"
    fi
fi
