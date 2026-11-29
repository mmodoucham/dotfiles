#!/usr/bin/env bash
# Compatibility entry point; all project selection lives in the shared launcher.
set -euo pipefail
exec "$HOME/.local/bin/project" "$@"
