#!/usr/bin/env python3
import json
import os
import random
import time
from datetime import datetime, timezone

LOG_FILE_PATH = "/var/log/app/output.log"

# Ensure the target directory exists
os.makedirs(os.path.dirname(LOG_FILE_PATH), exist_ok=True)

def write_log(payload: dict) -> None:
    with open(LOG_FILE_PATH, "a", encoding="utf-8") as f:
        f.write(json.dumps(payload) + "\n")

print("Starting checkout application workload...")

# Simulate ongoing web traffic and periodic database connectivity failures
while True:
    is_error = random.random() < 0.3  # 30% failure rate
    timestamp = datetime.now(timezone.utc).isoformat()

    if is_error:
        error_payload = {
            "timestamp": timestamp,
            "level": "ERROR",
            "service": "checkout-service",
            "status": 500,
            "message": "FATAL: Database connection pool exhausted at max_connections=16"
        }
        write_log(error_payload)
    else:
        info_payload = {
            "timestamp": timestamp,
            "level": "INFO",
            "service": "checkout-service",
            "status": 200,
            "latency_ms": random.randint(25, 140),
            "message": "Payment processed successfully"
        }
        write_log(info_payload)

    time.sleep(2)
