#!/usr/bin/env python3
"""Read-only diagnostics for a linked dotfiles installation."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess


TOOLS = {
    "brew": "Install Homebrew, then run the reviewed scripts/setup.sh",
    "stow": "brew install stow",
    "zsh": "brew install zsh",
    "git": "brew install git",
    "tmux": "brew install tmux",
    "fzf": "brew install fzf",
    "zed": "Install Zed and its CLI (Zed command palette: cli: install)",
    "pre-commit": "brew install pre-commit",
    "bats": "brew install bats-core",
    "shellcheck": "brew install shellcheck",
    "shfmt": "brew install shfmt",
    "stylua": "brew install stylua",
    "luacheck": "brew install luacheck",
    "python3": "brew install python",
}
CONFIG_FILES = (
    "zsh/.zshrc", "zsh/runtime.zsh", "tmux/tmux.conf", "aerospace/aerospace.toml",
    "ghostty/config", "zed/settings.json", "zed/keymap.json", "hammerspoon/init.lua",
)
COMMANDS = {
    "project": "scripts/project.sh",
    "dotfiles-focus": "scripts/focus.sh",
    "theme-switch": "config/theme/switch.sh",
    "theme-cycle": "config/theme/cycle.sh",
    "theme-list": "config/theme/list.sh",
}


def check(root: Path, home: Path) -> int:
    failures = 0

    def report(level: str, label: str, detail: str) -> None:
        nonlocal failures
        if level == "FAIL":
            failures += 1
        print(f"{level} {label}: {detail}")

    for tool, repair in TOOLS.items():
        executable = shutil.which(tool)
        report("OK" if executable else "FAIL", f"tool {tool}", executable or repair)
    for tool in ("claude", "gh", "shortcuts"):
        executable = shutil.which(tool)
        report("OK" if executable else "WARN", f"optional {tool}",
               executable or "not installed; related features are unavailable")

    config = home / ".config"
    links = [(root / "config" / name, config / name) for name in CONFIG_FILES]
    links += [(root / "zsh" / name, home / name) for name in (".zshenv", ".zprofile")]
    links += [(root / source, home / ".local/bin" / name) for name, source in COMMANDS.items()]
    links += [(root / "config/hammerspoon/init.lua", home / ".hammerspoon/init.lua")]
    for source, target in links:
        if not source.exists():
            continue
        try:
            matches = target.resolve(strict=True) == source.resolve(strict=True)
        except (OSError, RuntimeError):
            matches = False
        report("OK" if matches else "FAIL", f"link {target}",
               "managed by this checkout" if matches else "review conflicts, then run make link")

    nvm_dir = Path(os.environ.get("NVM_DIR", str(home / ".nvm")))
    brew_prefix = Path(os.environ.get("HOMEBREW_PREFIX", "/opt/homebrew"))
    nvm_available = any(path.is_file() for path in (nvm_dir / "nvm.sh", brew_prefix / "opt/nvm/nvm.sh"))
    report("OK" if nvm_available else "WARN", "optional NVM",
           "loader found" if nvm_available else "brew install nvm; see config/zsh/runtime.zsh")

    shortcuts = shutil.which("shortcuts")
    if shortcuts:
        try:
            result = subprocess.run([shortcuts, "list"], capture_output=True, text=True, timeout=10, check=False)
            required = {"Focus Status", "DND On", "DND Off", "Focus Coding", "Focus Off"}
            missing = required - set(result.stdout.splitlines())
            if result.returncode:
                report("WARN", "Focus shortcuts", "could not list; see config/hammerspoon/README.md")
            elif missing:
                report("WARN", "Focus shortcuts", "create: " + ", ".join(sorted(missing)))
            else:
                report("OK", "Focus shortcuts", "all five names present (not executed)")
        except (OSError, subprocess.TimeoutExpired):
            report("WARN", "Focus shortcuts", "listing failed or timed out; no shortcuts executed")
    else:
        report("WARN", "Focus shortcuts", "unavailable; see config/hammerspoon/README.md")

    for app in ("Hammerspoon", "Karabiner-Elements", "AeroSpace"):
        installed = any((base / f"{app}.app").is_dir() for base in (Path("/Applications"), home / "Applications"))
        report("OK" if installed else "WARN", f"optional app {app}",
               "installed" if installed else "install the app from config/brew/Brewfile")
    report("MANUAL", "macOS permissions", "verify Accessibility for Hammerspoon/AeroSpace and Karabiner permissions")
    report("MANUAL", "launchers", "verify Hammerspoon login item and Raycast script directory")
    report("MANUAL", "Hammerspoon config", "if MJConfigFile was customized, verify hs.configdir points to this checkout")
    report("MANUAL", "services", "check brew services list; doctor does not start or reload services")
    print(f"\n{failures} failure(s); warnings and manual checks do not change the exit status.")
    return 1 if failures else 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    args = parser.parse_args()
    return check(args.root.resolve(), Path.home())


if __name__ == "__main__":
    raise SystemExit(main())
