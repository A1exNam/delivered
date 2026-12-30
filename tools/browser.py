"""Shared Chromium discovery and Playwright launch helpers.

The project can use a system Chromium, an explicit ``CHROMIUM`` path, or a
Chrome for Testing download stored next to the repository.  Keeping discovery
here makes every browser check use the same executable and launch flags.
"""

from __future__ import annotations

import os
import shutil
import subprocess
import tempfile
from pathlib import Path
from typing import Iterable


REPO_ROOT = Path(__file__).resolve().parents[1]


def _candidate_paths() -> Iterable[Path]:
    explicit = os.environ.get("CHROMIUM")
    if explicit:
        yield Path(explicit).expanduser()

    for name in ("chromium", "chromium-browser", "google-chrome", "google-chrome-stable", "chrome"):
        found = shutil.which(name)
        if found:
            yield Path(found)

    for root in (REPO_ROOT, REPO_ROOT.parent):
        yield root / ".chromium" / "chrome-linux64" / "chrome"
        yield root / ".chromium" / "chrome-headless-shell-linux64" / "chrome-headless-shell"

    cache_roots = [Path.home() / ".cache" / "ms-playwright"]
    playwright_root = os.environ.get("PLAYWRIGHT_BROWSERS_PATH")
    if playwright_root:
        cache_roots.append(Path(playwright_root).expanduser())
    for root in cache_roots:
        if not root or not root.is_dir():
            continue
        yield from root.glob("chromium-*/chrome-linux/chrome")
        yield from root.glob("chromium_headless_shell-*/chrome-linux/headless_shell")


def _is_runnable(path: Path) -> bool:
    if not path.is_file() or not os.access(path, os.X_OK):
        return False
    try:
        version = subprocess.run(
            [str(path), "--version"],
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            timeout=8,
            check=False,
        )
        if version.returncode != 0 or not version.stdout.strip():
            return False
        with tempfile.TemporaryDirectory(prefix="chromium-smoke-") as profile:
            flags = [
                str(path),
                "--headless=new",
                "--disable-gpu",
                "--disable-dev-shm-usage",
                "--disable-crashpad",
                "--no-first-run",
                "--no-default-browser-check",
                f"--user-data-dir={profile}",
                "--dump-dom",
            ]
            if os.environ.get("CHROMIUM_NO_SANDBOX", "").lower() in {"1", "true", "yes"}:
                flags.append("--no-sandbox")
            flags.append("data:text/html,chromium-smoke")
            smoke = subprocess.run(
                flags,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                timeout=15,
                check=False,
            )
    except (OSError, subprocess.SubprocessError):
        return False
    return smoke.returncode == 0 and "chromium-smoke" in smoke.stdout


def chromium_path() -> str:
    """Return a runnable Chromium executable or raise an actionable error."""

    seen: set[Path] = set()
    for candidate in _candidate_paths():
        candidate = candidate.resolve()
        if candidate in seen:
            continue
        seen.add(candidate)
        if _is_runnable(candidate):
            return str(candidate)
    raise RuntimeError(
        "Chromium не найден. Укажите CHROMIUM=/полный/путь/к/chrome "
        "или выполните: python3 tools/chromium_runner.py --install-chromium"
    )


def chromium_args(extra: Iterable[str] = ()) -> list[str]:
    """Return safe defaults shared by Playwright browser checks."""

    args = ["--enable-unsafe-swiftshader", "--disable-dev-shm-usage"]
    if os.environ.get("CHROMIUM_NO_SANDBOX", "").lower() in {"1", "true", "yes"}:
        args.append("--no-sandbox")
    for value in extra:
        if value not in args:
            args.append(value)
    return args


def launch_chromium(playwright, *, args: Iterable[str] = (), **kwargs):
    """Launch Chromium through Playwright using the shared resolver."""

    return playwright.chromium.launch(
        executable_path=chromium_path(),
        args=chromium_args(args),
        **kwargs,
    )


if __name__ == "__main__":
    print(chromium_path())
