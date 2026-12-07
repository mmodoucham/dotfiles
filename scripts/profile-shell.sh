#!/usr/bin/env bash
# Measure normal login-shell startup without rewriting configuration.
set -euo pipefail

runs="${1:-5}"
if [ "$#" -gt 1 ] || [[ ! "$runs" =~ ^([1-9]|1[0-9]|20)$ ]]; then
    echo 'Usage: profile-shell.sh [runs: 1-20]' >&2
    exit 1
fi
command -v zsh >/dev/null || {
    echo 'zsh is required' >&2
    exit 1
}
profile_dir=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-profile.XXXXXX")
trap 'rm -rf -- "$profile_dir"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
echo 'Measuring normal zsh login startup, including machine-local configuration.'
echo 'The optional fastfetch greeting is disabled for these measurements.'
for ((index = 1; index <= runs; index++)); do
    if ! /usr/bin/time -p env DOTFILES_FASTFETCH=0 zsh -lic exit >/dev/null 2>"$profile_dir/time"; then
        cat "$profile_dir/time" >&2
        exit 1
    fi
    elapsed=$(awk '/^real / {print $2}' "$profile_dir/time")
    printf 'Run %s: %s seconds\n' "$index" "$elapsed"
    printf '%s\n' "$elapsed" >>"$profile_dir/results"
done
awk '{total += $1} END {printf "Average startup: %.3f seconds (%d runs)\n", total/NR, NR}' "$profile_dir/results"
