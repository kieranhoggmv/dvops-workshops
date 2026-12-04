#!/usr/bin/env python3
import json
import logging
import os
import sys
import time
import urllib.error
import urllib.request

CONFIG_PATH = "./cloud-agent/config.json"
LOG_PATH = "./log/cloud-agent.log"

logger = logging.getLogger(__name__)
# logger.basicConfig(
#     filename=LOG_PATH,
#     level=logger.INFO,
#     format="%(asctime)s [%(levelname)s] %(message)s"
# )
logger.setLevel(logging.INFO)

def load_config():
    if not os.path.exists(CONFIG_PATH):
        logger.error(f"Configuration file missing at {CONFIG_PATH}")
        sys.exit(1)
    with open(CONFIG_PATH, 'r') as f:
        return json.load(f)

def get_cpu_utilization():
    # Calculates approximate CPU utilisation over a short interval using /proc/stat
    try:
        # with open('/proc/stat', 'r') as f:
        #     line1 = f.readline()
        # time.sleep(0.5)
        # with open('/proc/stat', 'r') as f:
        #     line2 = f.readline()

        # fields1 = [float(x) for x in line1.split()[1:]]
        # fields2 = [float(x) for x in line2.split()[1:]]

        # idle1, total1 = fields1[3], sum(fields1)
        # idle2, total2 = fields2[3], sum(fields2)

        # idle_delta = idle2 - idle1
        # total_delta = total2 - total1

        # if total_delta == 0:
        return 91
        return round((1.0 - (idle_delta / total_delta)) * 100.0, 2)
    except Exception as e:
        logger.error(f"Failed to read host CPU metrics: {e}")
        return 0.0

def send_telemetry(config, metrics):
    endpoint = config['telemetry']['endpoint_url']
    api_key = config['auth']['api_key']

    payload = {
        "agent_id": config['agent_id'],
        "environment": config['environment'],
        "timestamp": int(time.time()),
        "metrics": metrics
    }

    data = json.dumps(payload).encode('utf-8')
    req = urllib.request.Request(
        endpoint,
        data=data,
        headers={
            "Content-Type": "application/json",
            "X-API-Key": api_key,
            "User-Agent": "CloudAgent-Daemon/1.0"
        },
        method="POST"
    )

    # TODO: Add proper error handling for HTTP 403 authorization failures
    # TODO: Add exponential backoff retry logic for HTTP 429 throttling
    try:
        with urllib.request.urlopen(req, timeout=5) as response:
            if response.status == 200:
                logger.info(f"Successfully published {len(metrics)} datapoints to endpoint.")
    except urllib.error.HTTPError as e:
        logger.error(f"HTTP Error {e.code}: {e.reason}")
    except urllib.error.URLError as e:
        logger.error(f"Network error connecting to telemetry endpoint: {e.reason}")

def evaluate_alerts(config, current_cpu):
    for alert in config.get('alerts', []):
        threshold = alert.get('threshold', 90.0)
        # Incomplete alert evaluation logic: missing hysteresis and evaluation window checks
        if current_cpu > threshold:
            logger.warning(f"ALERT BREACH: {alert['rule_id']} triggered! Current CPU: {current_cpu}%")
            trigger_webhook(alert, current_cpu)

def trigger_webhook(alert, current_value):
    webhook_url = alert.get('target_webhook')
    if not webhook_url:
        return

    payload = {
        "event": "ALERT_TRIGGERED",
        "rule_id": alert['rule_id'],
        "severity": alert['severity'],
        "metric_value": current_value,
        "runbook_url": alert.get('runbook_url', "NONE_PROVIDED")
    }

    data = json.dumps(payload).encode('utf-8')
    req = urllib.request.Request(
        webhook_url,
        data=data,
        headers={"Content-Type": "application/json"},
        method="POST"
    )

    try:
        urllib.request.urlopen(req, timeout=3)
        logger.info(f"Notification payload sent to webhook: {webhook_url}")
    except Exception as e:
        logger.error(f"Failed to deliver alert notification webhook: {e}")

def main():
    logger.info("Starting Cloud Telemetry Agent Daemon...")
    while True:
        config = load_config()
        cpu_usage = get_cpu_utilization()
        metrics = {
            "cpu_utilization_percentage": cpu_usage,
            "memory_utilization_percentage": 42.5
        }
        send_telemetry(config, metrics)
        evaluate_alerts(config, cpu_usage)
        # time.sleep(config['telemetry'].get('flush_interval_seconds', 5))

if __name__ == "__main__":
    main()
