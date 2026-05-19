# Dotfiles top-level Makefile.
# Common workflow targets — keep these idempotent.

DOTFILES := $(CURDIR)
CONFIG   := $(DOTFILES)/config
THEME    := $(shell cat $(HOME)/.config/theme/current 2>/dev/null)

.PHONY: help sync link theme reload check fmt clean

help:
	@echo "make targets:"
	@echo "  sync     relink configs, re-apply theme, reload sketchybar/tmux"
	@echo "  link     stow configs (symlink into ~/.config and ~)"
	@echo "  theme    re-apply current theme ($(THEME))"
	@echo "  reload   reload sketchybar + tmux + borders"
	@echo "  check    run shellcheck + stylua --check"
	@echo "  fmt      run shfmt + stylua"

link:
	@bash scripts/stow.sh

theme:
	@[ -n "$(THEME)" ] || { echo "no active theme; run theme-switch <name>"; exit 1; }
	@bash $(CONFIG)/theme/switch.sh $(THEME)

reload:
	@sketchybar --reload 2>/dev/null || true
	@tmux info >/dev/null 2>&1 && tmux source-file $(HOME)/.config/tmux/tmux.conf || true
	@brew services restart borders >/dev/null 2>&1 || true
	@echo "reloaded: sketchybar, tmux, borders"

sync: link theme reload
	@echo "sync complete"

check:
	@command -v shellcheck >/dev/null && shellcheck scripts/*.sh $(CONFIG)/theme/*.sh || echo "shellcheck not installed"
	@command -v stylua >/dev/null && stylua --check $(CONFIG)/sketchybar $(CONFIG)/nvim 2>/dev/null || echo "stylua not installed"

fmt:
	@command -v shfmt >/dev/null && shfmt -w -i 4 scripts/*.sh $(CONFIG)/theme/*.sh || echo "shfmt not installed"
	@command -v stylua >/dev/null && stylua $(CONFIG)/sketchybar $(CONFIG)/nvim 2>/dev/null || true
