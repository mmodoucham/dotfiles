#!/usr/bin/env python3
"""Read-only diagnostics for a linked dotfiles installation."""

import argparse
import os
from pathlib import Path
import platform
import shutil
import subprocess


# tool -> (Homebrew package, Arch package); None means no package hint.
PACKAGES = {
    "stow": ("stow", "stow"),
    "zsh": ("zsh", "zsh"),
    "git": ("git", "git"),
    "tmux": ("tmux", "tmux"),
    "fzf": ("fzf", "fzf"),
    "zed": (None, "zed"),
    "pre-commit": ("pre-commit", "pre-commit"),
    "bats": ("bats-core", "bats"),
    "shellcheck": ("shellcheck", "shellcheck"),
    "shfmt": ("shfmt", "shfmt"),
    "stylua": ("stylua", "stylua"),
    "luacheck": ("luacheck", "luacheck"),
    "python3": ("python", "python"),
}
# Alternative executable names; Arch packages Zed as `zeditor`.
ALIASES = {"zed": ("zed", "zeditor")}
SHARED_CONFIG_FILES = (
    "zsh/.zshrc", "zsh/runtime.zsh", "tmux/tmux.conf", "ghostty/config",
    "zed/settings.json", "zed/keymap.json",
)
OS_CONFIG_FILES = {
    "macos": ("aerospace/aerospace.toml", "hammerspoon/init.lua"),
    "linux": (),
}
MANUAL_CHECKS = {
    "macos": (
        ("macOS permissions", "verify Accessibility for Hammerspoon/AeroSpace and Karabiner permissions"),
        ("launchers", "verify Hammerspoon login item and Raycast script directory"),
        ("Hammerspoon config", "if MJConfigFile was customized, verify hs.configdir points to this checkout"),
        ("services", "check brew services list; doctor does not start or reload services"),
    ),
    "linux": (
        ("Hyprland config", "run hyprctl configerrors inside the Omarchy session"),
        ("monitors", "check the monitor models in linux/hypr/monitors.lua"),
        ("keyd", "compare /etc/keyd/default.conf with linux/keyd/default.conf; systemctl status keyd"),
        ("services", "systemctl --user status dock-display-recover audio-follow syncthing"),
    ),
}
COMMANDS = {
    "project": "scripts/project.sh",
    "dotfiles-focus": "scripts/focus.sh",
    "theme-switch": "config/theme/switch.sh",
    "theme-cycle": "config/theme/cycle.sh",
    "theme-list": "config/theme/list.sh",
}


def detect_os() -> str:
    value = os.environ.get("DOTFILES_OS") or platform.system()
    return {"Darwin": "macos", "macos": "macos", "Linux": "linux", "linux": "linux"}.get(value, "unknown")


def repair_hint(tool: str, system: str) -> str:
    brew_pkg, arch_pkg = PACKAGES[tool]
    if system == "linux":
        return f"sudo pacman -S --needed {arch_pkg}"
    if brew_pkg is None:
        return "Install Zed and its CLI (Zed command palette: cli: install)"
    return f"brew install {brew_pkg}"


def find_tool(tool: str) -> str | None:
    for name in ALIASES.get(tool, (tool,)):
        executable = shutil.which(name)
        if executable:
            return executable
    return None


def check_macos_extras(home: Path, report) -> None:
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


def omarchy_links(root: Path, home: Path) -> list[tuple[Path, Path]]:
    """Links scripts/setup-linux.sh creates for the Omarchy layer in linux/."""
    linux = root / "linux"
    links = [(linux / "hypr" / name, home / ".config/hypr" / name)
             for name in ("mac-layer.lua", "monitors.lua", "hyprsunset.conf")]
    plugins = linux / "omarchy/plugins"
    if plugins.is_dir():
        links += [(plugin, home / ".config/omarchy/plugins" / plugin.name)
                  for plugin in sorted(plugins.iterdir()) if plugin.is_dir()]
    bin_dir = linux / "bin"
    if bin_dir.is_dir():
        links += [(command, home / ".local/bin" / command.name) for command in sorted(bin_dir.iterdir())]
    return links


def check_linux_extras(report) -> None:
    for tool in ("hyprctl", "omarchy", "keyd", "mise"):
        executable = shutil.which(tool)
        report("OK" if executable else "WARN", f"optional {tool}",
               executable or "part of Omarchy; re-run scripts/setup-linux.sh")


def check(root: Path, home: Path) -> int:
    system = detect_os()
    failures = 0

    def report(level: str, label: str, detail: str) -> None:
        nonlocal failures
        if level == "FAIL":
            failures += 1
        print(f"{level} {label}: {detail}")

    if system == "macos":
        brew = shutil.which("brew")
        report("OK" if brew else "FAIL", "tool brew",
               brew or "Install Homebrew, then run the reviewed scripts/setup.sh")
    for tool in PACKAGES:
        executable = find_tool(tool)
        report("OK" if executable else "FAIL", f"tool {tool}", executable or repair_hint(tool, system))
    for tool in ("claude", "gh"):
        executable = shutil.which(tool)
        report("OK" if executable else "WARN", f"optional {tool}",
               executable or "not installed; related features are unavailable")

    config = home / ".config"
    config_files = SHARED_CONFIG_FILES + OS_CONFIG_FILES.get(system, ())
    links = [(root / "config" / name, config / name) for name in config_files]
    links += [(root / "zsh" / ".zshenv", home / ".zshenv")]
    links += [(root / source, home / ".local/bin" / name) for name, source in COMMANDS.items()]
    if system == "macos":
        links += [(root / "config/hammerspoon/init.lua", home / ".hammerspoon/init.lua")]
    elif system == "linux":
        links += omarchy_links(root, home)
    link_repair = "re-run scripts/setup-linux.sh" if system == "linux" else "make link"
    for source, target in links:
        if not source.exists():
            continue
        try:
            matches = target.resolve(strict=True) == source.resolve(strict=True)
        except (OSError, RuntimeError):
            matches = False
        report("OK" if matches else "FAIL", f"link {target}",
               "managed by this checkout" if matches else f"review conflicts, then {link_repair}")

    if system == "macos":
        nvm_dir = Path(os.environ.get("NVM_DIR", str(home / ".nvm")))
        brew_prefix = Path(os.environ.get("HOMEBREW_PREFIX", "/opt/homebrew"))
        nvm_available = any(path.is_file() for path in (nvm_dir / "nvm.sh", brew_prefix / "opt/nvm/nvm.sh"))
        report("OK" if nvm_available else "WARN", "optional NVM",
               "loader found" if nvm_available else "brew install nvm; see config/zsh/runtime.zsh")

    if system == "macos":
        check_macos_extras(home, report)
    elif system == "linux":
        check_linux_extras(report)
    for label, detail in MANUAL_CHECKS.get(system, ()):
        report("MANUAL", label, detail)
    print(f"\n{failures} failure(s); warnings and manual checks do not change the exit status.")
    return 1 if failures else 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parent.parent)
    args = parser.parse_args()
    return check(args.root.resolve(), Path.home())


if __name__ == "__main__":
    raise SystemExit(main())
