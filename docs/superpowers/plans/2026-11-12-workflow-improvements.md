# Dotfiles workflow implementation plan

> Execute the approved checks/setup and project-launching improvements with regression tests and a final independent review.

**Goal:** Make verification failures visible, bootstrap safe to rerun around existing terminal sessions, and project launching consistent across entry points.

**Architecture:** Keep Bash, GNU Make, Stow, and Bats. Extract small setup/check helpers where isolation makes behavior testable. Add one project launcher with a machine-local roots file; existing shell, tmux, Raycast, and scaffold entry points delegate to it.

**Spec:** User-approved recommendations in this chat, November 12, 2026. Remaining editor/runtime/Focus improvements are a separate scope question pending the user's response.

## Constraints

- Preserve unrelated changes and do not run bootstrap against the live machine.
- Support the macOS system Bash; quote paths and avoid evaluating project names as shell code.
- Test external effects with isolated homes and command stubs; never attach tests to the user's tmux server.
- No new framework or session manager required. Default project editor: Zed.
- Do not commit, publish, or install live configuration as part of this implementation.

## Tasks

- [x] Checks/setup: add failing tests for check exit propagation, reload failures, per-file syntax checking, and isolated tmux bootstrap; implement and run focused tests. Own Makefile, CI, setup helpers, and corresponding tests.
- [x] Launcher: add failing tests for same-name paths, spaces/metacharacters, cancellation, session reuse, GUI/terminal behavior, and downstream errors; implement scripts/project.sh and wrappers. Configure roots through a line-based local file. Use path-derived session identities and explicit arguments.
- [x] Integration: add launcher links through Stow/setup, keep uninstall symmetric, update project scaffolding and Raycast integration, and document commands/configuration. Run the full Bats suite and appropriate lint/syntax checks.
- [x] Review: independent code/security review, fix material findings, rerun affected checks, and report remaining live-desktop verification limits.

## Review focus

- Failed dependencies must return failure rather than a success message.
- Setup must never terminate or reconfigure an existing default tmux server.
- Two repositories/worktrees with identical basenames must remain distinct.
- Project paths with whitespace or shell syntax must be treated as data.
- Launchers must not type commands into whichever app happens to have focus.

## Verification record

- Regression tests were observed failing before the associated changes.
- Whole suite and repository pre-commit hooks passed; final rerun includes the review fixes.
- Review fixed preservation of unrelated command symlinks and relative scaffold roots.
- Live bootstrap, service reloads, and GUI launches were not performed.
- User subsequently approved all remaining improvements.

## Remaining work approved

- [x] Zed: track a minimal Vim-mode settings/keymap baseline and dotfiles maintenance tasks, using official settings documentation. Keep terminal Git editor separate.
- [x] Shell: test ancestor-aware NVM selection, startup selection, default restoration, optional dependencies, and add an opt-in profiling command.
- [x] Focus: centralize manual and call changes, query current Focus before automatic changes, track ownership, serialize transitions, and test failures without live macOS actions.
- [x] Diagnostics: add read-only make doctor for required/optional dependencies, managed links, and manual setup checks with repair instructions.
- [x] Documentation: correct shortcut mismatches and add a generated shortcut reference plus validation to prevent drift.
- [x] Run all tests, hooks, and independent review again.

Final verification: 99 Bats tests pass; all hooks (including new/untracked files),
Bash/Zsh syntax, generated shortcut checks, and independent review pass.
Installed reviewed command links; no bootstrap, live Focus action, or GUI test
was run. Doctor confirms installed core tools and flags pending configuration
links and manual Focus setup. Existing local Zed settings were not overwritten.
