#!/usr/bin/env bash
# Build from a unique checkout; interrupted or failed builds never poison reruns.
set -euo pipefail

build_dir=$(mktemp -d "${TMPDIR:-/tmp}/dotfiles-sbarlua.XXXXXX")
trap 'rm -rf -- "$build_dir"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
git clone https://github.com/FelixKratz/SbarLua.git "$build_dir/source"
cd "$build_dir/source"
make install
