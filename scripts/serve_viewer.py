"""Launch the Three.js Interactive 3D Machine Simulator in the default browser."""

from __future__ import annotations

import functools
import http.server
import socket
import sys
import threading
import webbrowser
from pathlib import Path

DOCS_DIR = Path(__file__).resolve().parent.parent / "docs"


class QuietHandler(http.server.SimpleHTTPRequestHandler):
    def log_message(self, format: str, *args: object) -> None:
        pass


def pick_port(preferred: int = 8000) -> int:
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        if s.connect_ex(("127.0.0.1", preferred)) != 0:
            return preferred
    with socket.socket(socket.AF_INET, socket.SOCK_STREAM) as s:
        s.bind(("127.0.0.1", 0))
        return int(s.getsockname()[1])


def main() -> None:
    if not (DOCS_DIR / "index.html").exists():
        print(f"Error: {DOCS_DIR / 'index.html'} not found.", file=sys.stderr)
        sys.exit(1)

    port = pick_port(8000)
    handler = functools.partial(QuietHandler, directory=str(DOCS_DIR))
    server = http.server.ThreadingHTTPServer(("127.0.0.1", port), handler)
    url = f"http://127.0.0.1:{port}/"
    print(f"Modular CoreXY 3D Simulator running at: {url}")
    print("Press Ctrl+C to stop.")

    threading.Timer(0.6, lambda: webbrowser.open(url)).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nViewer stopped.")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
