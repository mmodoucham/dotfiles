# Dotfiles top-level Makefile.
# Common workflow targets — keep these idempotent.

DOTFILES := $(CURDIR)
CONFIG   := $(DOTFILES)/config
THEME    := $(shell cat $(HOME)/.config/theme/current 2>/dev/null)

.PHONY: help sync link theme omarchy-themes reload check check-shell check-shortcuts shortcuts doctor profile-shell test fmt hooks-install

help:
	@echo "make targets:"
	@echo "  sync     relink configs, re-apply theme, reload sketchybar/tmux"
	@echo "  link     stow configs (symlink into ~/.config and ~)"
	@echo "  theme    re-apply current theme ($(THEME))"
	@echo "  omarchy-themes   import Omarchy's themes (OMARCHY=dir to use a local copy)"
	@echo "  reload   reload sketchybar + tmux + borders"
	@echo "  check    run pre-commit checks (may format files)"
	@echo "  check-shell  check Bash and Zsh syntax"
	@echo "  test     run Bats regression tests"
	@echo "  doctor   diagnose dependencies, links, and manual setup (read-only)"
	@echo "  profile-shell   measure login shell startup"
	@echo "  shortcuts / check-shortcuts   regenerate / verify shortcut reference"
	@echo "  fmt      run shfmt + stylua"

link:
	@bash scripts/stow.sh

theme:
	@[ -n "$(THEME)" ] || { echo "no active theme; run theme-switch <name>"; exit 1; }
	@bash $(CONFIG)/theme/switch.sh $(THEME)

# Import Omarchy's themes into config/theme. Uses OMARCHY (an Omarchy checkout
# or ~/.local/share/omarchy) when set, otherwise upstream at OMARCHY_REF.
# Themes include Lua that Neovim runs, so upstream is pinned to a reviewed
# commit: bump OMARCHY_REF deliberately and review `git diff config/theme`.
OMARCHY_REF ?= a5874a35ffd4c5ce111ed113776f858789504d98

omarchy-themes:
	@if [ -n "$(OMARCHY)" ]; then \
		python3 scripts/import-omarchy-themes.py --from "$(OMARCHY)"; \
	else \
		tmp=$$(mktemp -d) && trap 'rm -rf "$$tmp"' EXIT && \
		git init -q "$$tmp/omarchy" && \
		git -C "$$tmp/omarchy" fetch -q --depth 1 https://github.com/basecamp/omarchy "$(OMARCHY_REF)" && \
		git -C "$$tmp/omarchy" checkout -q FETCH_HEAD && \
		python3 scripts/import-omarchy-themes.py --from "$$tmp/omarchy"; \
	fi
	@echo "Review the imported themes before applying one: git diff config/theme"

reload:
	@bash scripts/reload.sh

sync: link theme reload
	@echo "sync complete"

check:
	@command -v pre-commit >/dev/null || { echo "Install pre-commit before running make check" >&2; exit 1; }
	@pre-commit run --all-files

check-shell:
	@bash scripts/check-shell.sh

doctor:
	@python3 scripts/doctor.py

profile-shell:
	@bash scripts/profile-shell.sh

shortcuts:
	@python3 scripts/shortcuts.py --write

check-shortcuts:
	@python3 scripts/shortcuts.py --check

test:
	@bats tests

fmt:
	@command -v shfmt >/dev/null || { echo "Install shfmt before running make fmt" >&2; exit 1; }
	@command -v stylua >/dev/null || { echo "Install stylua before running make fmt" >&2; exit 1; }
	@shfmt -w -i 4 -ci scripts/*.sh "$(CONFIG)"/theme/*.sh "$(CONFIG)"/raycast/scripts/*.sh "$(CONFIG)"/tmux/sessionizer.sh
	@stylua "$(CONFIG)/sketchybar" "$(CONFIG)/nvim" "$(CONFIG)/hammerspoon"

hooks-install:
	@pre-commit install
	@echo "pre-commit installed at .git/hooks/pre-commit"
