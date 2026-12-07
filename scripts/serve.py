"""Serve web/ and append POSTed reports to results/web-reports.jsonl.

Usage: python3 scripts/serve.py [port]
Android emulator reaches it at http://10.0.2.2:<port>/, iOS Simulator at http://localhost:<port>/.
"""
import http.server
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
WEB = ROOT / "web"
OUT = ROOT / "results" / "web-reports.jsonl"


class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **kw):
        super().__init__(*a, directory=str(WEB), **kw)

    def do_POST(self):
        if self.path != "/report":
            self.send_error(404)
            return
        n = int(self.headers.get("Content-Length", 0))
        data = json.loads(self.rfile.read(n) or b"{}")
        OUT.parent.mkdir(exist_ok=True)
        with OUT.open("a") as f:
            f.write(json.dumps(data) + "\n")
        print("report:", data.get("label"), data.get("devicePixelRatio"), data.get("innerWidth"), flush=True)
        self.send_response(204)
        self.end_headers()


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 8765
    http.server.ThreadingHTTPServer(("127.0.0.1", port), Handler).serve_forever()
