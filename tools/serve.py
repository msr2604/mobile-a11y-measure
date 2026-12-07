"""Serve the checks/ folder and save what test pages report.

Usage: python3 tools/serve.py <report-file.jsonl> [port]

Pages POST a JSON object to /report; each one is appended as a line to <report-file.jsonl>.
The Android emulator reaches this server at http://10.0.2.2:<port>/,
the iOS Simulator at http://localhost:<port>/.
"""
import http.server
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
CHECKS = ROOT / "checks"


def make_handler(out: pathlib.Path):
    class Handler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *a, **kw):
            super().__init__(*a, directory=str(CHECKS), **kw)

        def do_POST(self):
            if self.path != "/report":
                self.send_error(404)
                return
            n = int(self.headers.get("Content-Length", 0))
            try:
                data = json.loads(self.rfile.read(n) or b"{}")
            except json.JSONDecodeError:
                self.send_error(400)
                return
            with out.open("a") as f:
                f.write(json.dumps(data) + "\n")
            print("report:", data.get("label"), flush=True)
            self.send_response(204)
            self.end_headers()

    return Handler


if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    out = pathlib.Path(sys.argv[1]).resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    port = int(sys.argv[2]) if len(sys.argv) > 2 else 8791
    print(f"serving {CHECKS} on 127.0.0.1:{port}, reports -> {out}", flush=True)
    http.server.ThreadingHTTPServer(("127.0.0.1", port), make_handler(out)).serve_forever()
