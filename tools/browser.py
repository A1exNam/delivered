"""Shared Chromium discovery and Playwright launch helpers.

The project can use a system Chromium, an explicit ``CHROMIUM`` path, or a
Chrome for Testing download stored next to the repository.  Keeping discovery
here makes every browser check use the same executable and launch flags.
"""

from __future__ import annotations

import http.server
import os
import shutil
import subprocess
import tempfile
import threading
import time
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
    """Check a real page in Chromium on loopback HTTP, just like the game.

    Managed browsers can block data: navigation or never finish --dump-dom.
    Only a renderer that executes the page and creates WebGL 2 reports ready.
    """
    if not path.is_file() or not os.access(path, os.X_OK):
        return False

    ready = threading.Event()

    class Probe(http.server.BaseHTTPRequestHandler):
        def do_GET(self):
            if self.path == "/":
                self.send_response(200)
                self.send_header("Content-Type", "text/html")
                self.end_headers()
                self.wfile.write(
                    b"<!doctype html><canvas></canvas><script>"
                    b"if(document.querySelector('canvas').getContext('webgl2'))"
                    b"fetch('/ready');</script>"
                )
            else:
                self.send_response(204)
                self.end_headers()
                if self.path == "/ready":
                    ready.set()

        def log_message(self, fmt, *args):
            pass

    try:
        version = subprocess.run(
            [str(path), "--version"], capture_output=True, timeout=8, check=False,
        )
        if version.returncode or not (version.stdout or version.stderr).strip():
            return False
        with (
            tempfile.TemporaryDirectory(prefix="chromium-smoke-", ignore_cleanup_errors=True) as profile,
            http.server.ThreadingHTTPServer(("127.0.0.1", 0), Probe) as server,
        ):
            server.timeout = 0.15
            flags = [
                str(path), "--headless=new", "--disable-crashpad", "--no-first-run",
                "--no-default-browser-check", f"--user-data-dir={profile}",
                *chromium_args(), f"http://127.0.0.1:{server.server_port}/",
            ]
            with subprocess.Popen(flags, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL) as process:
                try:
                    deadline = time.monotonic() + 15
                    while process.poll() is None and time.monotonic() < deadline:
                        server.handle_request()
                        if ready.is_set():
                            return True
                finally:
                    if process.poll() is None:
                        process.terminate()
                        try:
                            process.wait(timeout=3)
                        except subprocess.TimeoutExpired:
                            process.kill()
    except (OSError, subprocess.SubprocessError):
        return False
    return False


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
