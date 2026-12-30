"""Build, serve and open the DELIVERED Web export in Chromium.

This command keeps the Web export on HTTP, which is required for WebAssembly
and browser storage.  It can download a self-contained Chrome for Testing copy
when an existing browser cannot actually launch the tests.
"""

from __future__ import annotations

import argparse
import http.server
import json
import os
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time
import urllib.request
import zipfile
from pathlib import Path
from urllib.parse import parse_qsl, urlencode, urlsplit, urlunsplit

from browser import REPO_ROOT, _is_runnable, chromium_args, chromium_path


CHROME_CHANNELS_URL = "https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json"


class WebHandler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".js": "application/javascript; charset=utf-8",
        ".mjs": "application/javascript; charset=utf-8",
        ".wasm": "application/wasm",
        ".json": "application/json; charset=utf-8",
    }

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()

    def log_message(self, fmt, *args):
        if os.environ.get("CHROMIUM_RUNNER_VERBOSE"):
            super().log_message(fmt, *args)


def _safe_extract(archive: zipfile.ZipFile, destination: Path) -> None:
    destination = destination.resolve()
    for member in archive.infolist():
        target = (destination / member.filename).resolve()
        if target != destination and destination not in target.parents:
            raise RuntimeError(f"Опасный путь в архиве Chrome: {member.filename}")
    archive.extractall(destination)


def _restore_launch_permissions(executable: Path) -> None:
    # ZipFile drops Unix executable bits. Chrome also starts Crashpad during
    # its real launch, even when the version probe succeeds without it.
    for binary in (executable, executable.with_name("chrome_crashpad_handler")):
        if binary.is_file() and not binary.is_symlink() and not os.access(binary, os.X_OK):
            binary.chmod(binary.stat().st_mode | 0o100)


def install_chromium(destination: Path) -> Path:
    """Download the latest stable Chrome for Testing for Linux x86_64."""

    destination = destination.resolve()
    executable = destination / "chrome-linux64" / "chrome"
    if executable.exists():
        _restore_launch_permissions(executable)
        if _is_runnable(executable):
            return executable
        version = subprocess.run(
            [str(executable), "--version"],
            check=False,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
        )
        if version.returncode == 0:
            raise RuntimeError(
                f"Установленный Chrome for Testing найден, но не запускается: {executable}"
            )

    with urllib.request.urlopen(CHROME_CHANNELS_URL, timeout=30) as response:
        manifest = json.load(response)
    stable = manifest["channels"]["Stable"]
    downloads = stable["downloads"]["chrome"]
    download = next(item["url"] for item in downloads if item["platform"] == "linux64")
    version = stable["version"]

    destination.parent.mkdir(parents=True, exist_ok=True)
    temporary = Path(tempfile.mkdtemp(prefix="chromium-download-", dir=destination.parent))
    archive_path = temporary / "chrome-linux64.zip"
    try:
        print(f"Загружаю Chrome for Testing {version}...", flush=True)
        with urllib.request.urlopen(download, timeout=1200) as response, archive_path.open("wb") as output:
            shutil.copyfileobj(response, output)
        if destination.exists():
            shutil.rmtree(destination)
        destination.mkdir(parents=True)
        with zipfile.ZipFile(archive_path) as archive:
            _safe_extract(archive, destination)
        _restore_launch_permissions(executable)
    finally:
        shutil.rmtree(temporary, ignore_errors=True)
    if not executable.is_file():
        raise RuntimeError(f"Chrome не найден после распаковки: {executable}")
    return executable


def _find_godot() -> str:
    explicit = os.environ.get("GODOT")
    if explicit and Path(explicit).is_file():
        return explicit
    candidates = [
        shutil.which("godot"),
        shutil.which("godot4"),
        str(REPO_ROOT.parent / ".godot-4.8" / "bin" / "godot"),
        str(REPO_ROOT / ".godot-4.8" / "bin" / "godot"),
    ]
    for candidate in candidates:
        if candidate and Path(candidate).is_file() and os.access(candidate, os.X_OK):
            return candidate
    raise RuntimeError("Godot не найден. Укажите GODOT=/полный/путь/к/godot.")


def _with_fresh(url: str) -> str:
    parts = urlsplit(url)
    query = dict(parse_qsl(parts.query, keep_blank_values=True))
    query["fresh"] = "1"
    return urlunsplit((parts.scheme, parts.netloc, parts.path, urlencode(query), parts.fragment))


def export_web(output: Path) -> None:
    output.mkdir(parents=True, exist_ok=True)
    target = output / "index.html"
    command = [
        _find_godot(),
        "--headless",
        "--path",
        str(REPO_ROOT),
        "--export-release",
        "Web",
        str(target),
    ]
    subprocess.run(command, check=True)


def validate_web(output: Path) -> None:
    required = ("index.html", "index.js", "index.pck", "index.wasm")
    missing = [name for name in required if not (output / name).is_file() or (output / name).stat().st_size == 0]
    if missing:
        raise RuntimeError(f"Web-экспорт неполный, отсутствуют: {', '.join(missing)}")


def serve(web: Path, port: int) -> tuple[http.server.ThreadingHTTPServer, str]:
    server = http.server.ThreadingHTTPServer(("127.0.0.1", port), lambda *args, **kwargs: WebHandler(*args, directory=str(web), **kwargs))
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    return server, f"http://127.0.0.1:{server.server_port}/"


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--web-dir", type=Path, help="готовый Web-каталог вместо нового экспорта")
    parser.add_argument("--output", type=Path, help="каталог для временного Web-экспорта")
    parser.add_argument("--skip-build", action="store_true", help="не запускать Godot, использовать --web-dir")
    parser.add_argument("--install-chromium", action="store_true", help="проверить Chromium и при необходимости скачать Chrome for Testing")
    parser.add_argument("--install-only", action="store_true", help="только скачать или проверить Chrome for Testing")
    parser.add_argument("--no-browser", action="store_true", help="только поднять HTTP-сервер")
    parser.add_argument("--headless", action="store_true", help="запустить Chromium без окна")
    parser.add_argument("--no-sandbox", action="store_true", help="добавить Chromium-флаг --no-sandbox")
    parser.add_argument("--fresh", action="store_true", help="начать Web-сборку с чистого прогресса")
    parser.add_argument("--port", type=int, default=8060, help="порт локального HTTP-сервера")
    parser.add_argument("--duration", type=float, default=0, help="остановить сервер через N секунд")
    parser.add_argument("--keep-build", action="store_true", help="не удалять временный экспорт после остановки")
    parser.add_argument("--browser-arg", action="append", default=[], help="дополнительный аргумент Chromium")
    return parser.parse_args()


def ensure_chromium() -> str:
    """Use a runnable existing browser and download a fallback only if needed."""

    try:
        return chromium_path()
    except RuntimeError as missing:
        print(f"Existing Chromium unavailable for tests: {missing}", flush=True)
        fallback = install_chromium(REPO_ROOT.parent / ".chromium")
        os.environ["CHROMIUM"] = str(fallback)
        return chromium_path()


def main() -> int:
    args = parse_args()
    if args.no_sandbox:
        os.environ["CHROMIUM_NO_SANDBOX"] = "1"
    if args.install_only:
        browser = ensure_chromium()
        version = subprocess.run(
            [str(browser), "--version"],
            check=True,
            stdout=subprocess.PIPE,
            text=True,
        ).stdout.strip()
        print(f"Chromium: {browser}")
        print(version)
        return 0

    temporary: Path | None = None
    if args.web_dir:
        web = args.web_dir.resolve()
    elif args.skip_build:
        raise SystemExit("--skip-build требует --web-dir")
    else:
        if args.output:
            web = args.output.resolve()
        else:
            temporary = Path(tempfile.mkdtemp(prefix="delivered-chromium-", dir=REPO_ROOT.parent))
            web = temporary / "web"
        export_web(web)

    validate_web(web)

    if args.install_chromium:
        browser = ensure_chromium()
        if args.no_browser:
            browser = None
    elif not args.no_browser:
        browser = ensure_chromium()
    else:
        browser = None

    server, base_url = serve(web, args.port)
    url = _with_fresh(base_url) if args.fresh else base_url
    print(f"Web-сборка: {web}", flush=True)
    print(f"Откройте в Chromium: {url}", flush=True)

    process: subprocess.Popen | None = None
    try:
        if browser:
            flags = ["--new-window", "--no-first-run", "--no-default-browser-check"]
            if args.headless:
                flags.append("--headless=new")
            if args.no_sandbox:
                flags.append("--no-sandbox")
            flags.extend(chromium_args(args.browser_arg))
            process = subprocess.Popen([browser, *flags, url])
            if args.duration > 0:
                time.sleep(args.duration)
                if process.poll() not in (None, 0):
                    raise RuntimeError(f"Chromium завершился с кодом {process.returncode}")
            else:
                return_code = process.wait()
                if return_code != 0:
                    raise RuntimeError(f"Chromium завершился с кодом {return_code}")
        elif args.duration > 0:
            time.sleep(args.duration)
        else:
            print("Сервер работает. Остановите его через Ctrl+C.", flush=True)
            while True:
                time.sleep(3600)
    except KeyboardInterrupt:
        pass
    finally:
        if process and process.poll() is None:
            process.send_signal(signal.SIGTERM)
            try:
                process.wait(timeout=5)
            except subprocess.TimeoutExpired:
                process.kill()
        server.shutdown()
        server.server_close()
        if temporary and not args.keep_build:
            shutil.rmtree(temporary, ignore_errors=True)
    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except RuntimeError as error:
        print(f"Ошибка: {error}", file=sys.stderr)
        raise SystemExit(2)
