import http.server
import socketserver
import os

PORT = 8000
DIRECTORY = "/opt/native-web/data"
os.chdir(DIRECTORY)

Handler = http.server.SimpleHTTPRequestHandler
with socketserver.TCPServer(("", PORT), Handler) as httpd:
    print(f"Serving at port {PORT}")
    httpd.serve_forever()
