#!/usr/bin/env python3
from http.server import HTTPServer, BaseHTTPRequestHandler
import json
import logging
import time

LOG_PATH = "./log/telemetry-server.log"
VALID_API_KEY = "uk-devops-lab-auth-key-88942"
logger = logging.getLogger(__name__)
logger.setLevel(logging.INFO)

class MockCloudServer(BaseHTTPRequestHandler):

    def log_message(self, format, *args):
        return

    def do_POST(self):
        content_length = int(self.headers.get('Content-Length', 0))
        post_data = self.rfile.read(content_length)

        try:
            payload = json.loads(post_data.decode('utf-8'))
        except json.JSONDecodeError:
            self.send_response(400)
            self.end_headers()
            self.wfile.write(b'{"error": "Invalid JSON"}')
            return

        path = self.path

        # Handle Telemetry Ingestion Endpoint
        if path == "/v1/telemetry":
            auth_header = self.headers.get("X-API-Key")
            if auth_header != VALID_API_KEY:
                logger.error(f"[MOCK_SERVER] HTTP 403 Forbidden: Invalid or missing API key '{auth_header}'")
                self.send_response(403)
                self.send_header("Content-Type", "application/json")
                self.end_headers()
                self.wfile.write(b'{"status": "ERROR", "message": "HTTP 403 Forbidden: Invalid Credentials"}')
                return

            logger.info(f"[MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent '{payload.get('agent_id')}' -> CPU: {payload.get('metrics', {}).get('cpu_utilization_percentage')}%")
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(b'{"status": "SUCCESS", "ingested_count": 2}')
            return

        # Handle Incident Webhook Target (PagerDuty Simulation)
        elif path == "/webhook/pagerduty":
            logger.info("=================== INCIDENT WEBHOOK RECEIVED ===================")
            logger.info(f" Event Type:    {payload.get('event')}")
            logger.info(f" Rule ID:       {payload.get('rule_id')}")
            logger.info(f" Severity:      {payload.get('severity')}")
            logger.info(f" Current Value: {payload.get('metric_value')}%")
            logger.info(f" Runbook URL:   {payload.get('runbook_url')}")
            logger.info("=================================================================")

            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.end_headers()
            self.wfile.write(b'{"status": "WEBHOOK_DELIVERED"}')
            return

        else:
            self.send_response(404)
            self.end_headers()

def run_server():
    server_address = ("127.0.0.1", 8080)
    httpd = HTTPServer(server_address, MockCloudServer)
    logger.info("[MOCK_SERVER] Listening on port 8080 for telemetry and webhook requests...")
    httpd.serve_forever()

if __name__ == "__main__":
    run_server()
