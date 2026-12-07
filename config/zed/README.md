# Zed baseline

Stow manages `settings.json` and `keymap.json`. This is a public baseline, not a
copy of a machine's private configuration. Review and merge existing settings
before linking; keep provider credentials and personal tokens out of these files.

- Vim mode and relative line numbers are enabled.
- `Cmd+Shift+R` opens the command palette, matching the user's preferred shortcut.
- `Cmd+Alt+T` opens the task picker. Repository maintenance tasks live in
  `.zed/tasks.json`, so they are only offered in this repository.
- `PROJECT_EDITOR=zed` selects the GUI project editor; `EDITOR=nvim` and Git's
  `core.editor=nvim` retain a terminal editor for commits and command-line tools.
- The extension IDs from `config/editors/zed.txt` are installed through
  `auto_install_extensions` when Zed starts with this configuration.

Language tooling uses Zed's defaults; indentation is two spaces, with four for
Shell Script and Python. Formatting runs on save. Project-specific preferences
belong in each project's `.zed/settings.json`.

References: [settings](https://zed.dev/docs/reference/all-settings),
[key bindings](https://zed.dev/docs/key-bindings), and
[tasks](https://zed.dev/docs/tasks).
