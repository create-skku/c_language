from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler
from pathlib import Path
import os
import webbrowser

os.chdir(Path(__file__).resolve().parent)
server = None
for port in range(8765, 8786):
    try:
        server = ThreadingHTTPServer(('127.0.0.1', port), SimpleHTTPRequestHandler)
        break
    except OSError:
        pass

if server is None:
    raise RuntimeError('Cannot start local server.')

url = f'http://127.0.0.1:{server.server_port}/index.html'
print(url)
webbrowser.open(url)
try:
    server.serve_forever()
except KeyboardInterrupt:
    server.server_close()
