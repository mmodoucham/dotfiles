#!/usr/bin/env python3
"""Generate the shortcut reference from tracked configuration (Python 3.11+)."""

import argparse
import html
import json
from pathlib import Path
import re
import shlex
import sys
import tomllib


def cell(value: str) -> str:
    return "<code>" + html.escape(value).replace("|", "&#124;").replace("\n", "<br>") + "</code>"


def table(title: str, rows: list[tuple[str, str]]) -> str:
    lines = [f"## {title}", "", "| Keys | Action |", "|------|--------|"]
    lines.extend(f"| {cell(key)} | {cell(action)} |" for key, action in rows)
    return "\n".join(lines) + "\n"


def tmux_bindings(path: Path) -> list[tuple[str, str]]:
    prefix = "C-b"
    rows = []
    for line in path.read_text().splitlines():
        if not re.match(r"^\s*(?:bind(?:-key)?\s|set(?:-option)?\s.*\bprefix\s)", line):
            continue
        tokens = shlex.split(line, comments=True)
        if not tokens:
            continue
        if tokens[0] in ("set", "set-option") and "prefix" in tokens:
            prefix = tokens[tokens.index("prefix") + 1]
        if tokens[0] not in ("bind", "bind-key"):
            continue
        index = 1
        key_table = "prefix"
        while tokens[index].startswith("-"):
            option = tokens[index]
            if option == "-n":
                key_table = "root"
            elif option in ("-T", "-N"):
                index += 1
                if option == "-T":
                    key_table = tokens[index]
            elif option != "-r":
                raise ValueError(f"Unsupported tmux bind option: {option}")
            index += 1
        key = tokens[index]
        if key_table == "prefix":
            key = f"Prefix ({prefix}) + {key}"
        elif key_table != "root":
            key = f"{key_table}: {key}"
        rows.append((key, shlex.join(tokens[index + 1 :])))
    return rows


def hammerspoon_bindings(path: Path) -> list[tuple[str, str]]:
    source = path.read_text()
    modifiers_match = re.search(r"local MEH_SHIFT\s*=\s*\{([^}]*)\}", source)
    if modifiers_match is None:
        raise ValueError("Cannot find Hammerspoon toggle modifiers")
    modifiers = json.loads("[" + modifiers_match.group(1) + "]")
    modifier_label = " + ".join(modifiers)
    if modifiers == ["cmd", "ctrl", "alt", "shift"]:
        modifier_label = "CapsLock + Shift"
    match = re.search(r"local bindings\s*=\s*\{(.*?)\n\}", source, re.S)
    if match is None:
        raise ValueError("Cannot find the Hammerspoon toggle bindings table")
    rows = []
    for line in match.group(1).splitlines():
        entry = re.fullmatch(
            r'\s*(?:\[("(?:\\.|[^"\\])*")\]|([a-zA-Z_]+))\s*=\s*("(?:\\.|[^"\\])*")\s*,?\s*(?:--.*)?',
            line,
        )
        if entry:
            key = json.loads(entry.group(1)) if entry.group(1) else entry.group(2)
            rows.append((f"{modifier_label} + {key}", f"Toggle {json.loads(entry.group(3))}"))
        elif line.strip() and not line.lstrip().startswith("--"):
            raise ValueError(f"Unsupported Hammerspoon binding: {line.strip()}")
    return rows


def generate(root: Path) -> str:
    sections = [
        "# Configured shortcuts\n\n"
        "Generated from tracked configuration. Run `make shortcuts` after changing bindings; "
        "`make check-shortcuts` detects drift.\n\n"
        "AeroSpace `cmd-ctrl-alt` means CapsLock (Meh). tmux keys are case-sensitive: "
        "`s` and `S` are different. This lists explicit bindings, not application defaults "
        "or plugin-provided shortcuts.\n"
    ]
    with (root / "config/aerospace/aerospace.toml").open("rb") as file:
        aerospace = tomllib.load(file)
    for mode, settings in aerospace["mode"].items():
        rows = []
        for key, action in settings["binding"].items():
            rows.append((key, " ; ".join(action) if isinstance(action, list) else action))
        sections.append(table(f"AeroSpace: {mode}", rows))
    sections.append(table("tmux", tmux_bindings(root / "config/tmux/tmux.conf")))
    zed = root / "config/zed/keymap.json"
    if zed.is_file():
        for keymap in json.loads(zed.read_text()):
            rows = [(key, action if isinstance(action, str) else json.dumps(action))
                    for key, action in keymap["bindings"].items()]
            sections.append(table(f"Zed: {keymap.get('context', 'Global')}", rows))
    toggles = root / "config/hammerspoon/toggle_apps.lua"
    if toggles.is_file():
        sections.append(table("Hammerspoon app toggles", hammerspoon_bindings(toggles)))
    return "\n".join(sections)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", action="store_true")
    mode.add_argument("--write", action="store_true")
    args = parser.parse_args()
    try:
        output = generate(args.root)
        target = args.root / "docs/shortcuts.md"
        if args.check:
            if not target.is_file() or target.read_text() != output:
                print("Shortcut reference is out of date; run make shortcuts.", file=sys.stderr)
                return 1
        elif args.write:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(output)
        else:
            print(output, end="")
    except (OSError, ValueError, KeyError, IndexError, TypeError) as error:
        print(f"Cannot generate shortcut reference: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
