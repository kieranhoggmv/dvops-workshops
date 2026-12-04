<style>
.box {
  display: Inline-block;  
  text-align: center;
  padding: 15px;
  background-color: #23EB9A;
  border-radius: 10px;
  align-items: Center;
  display: flex;
  justify-content: center;
  }
</style>

<svg width="100%" height="auto" viewBox="0 0 130 40" xmlns="http://www.w3.org/2000/svg"> <path d="M32.782 25.79c0 2.38-1.281 3.83-3.189 3.83-1.96 0-3.245-1.45-3.245-3.83v-8.043h-2.96v7.99c0 4.075 2.256 6.73 6.098 6.73 3.814 0 6.231-2.708 6.231-6.73v-7.99h-2.935zM41.546 12.031h-2.897v20.232h2.897zM57.64 17.763h-2.896v14.5h2.897zM70.247 17.763l-4.055 10.65-4.082-10.65h-3.09l5.682 14.5h2.953l5.681-14.5zM103.757 23.665l-1.711-.394c-1.048-.253-1.572-.815-1.572-1.574 0-1.04.965-1.685 2.261-1.657.8 0 1.601.253 2.372.647a8.7 8.7 0 0 1 2.097 1.406v-3.038c-.496-.365-2.289-1.602-4.607-1.602-3.199 0-5.13 2.137-5.13 4.496 0 2.22 1.572 3.316 3.642 3.822l1.654.393c1.463.337 2.18.872 2.18 1.884s-.856 1.967-2.428 1.967c-.993 0-1.987-.337-2.786-.788-.966-.506-1.683-1.124-1.876-1.32l-.055 3.091c.192.196 1.848 1.573 4.799 1.573 3.283 0 5.325-2.303 5.325-4.664.001-2.051-1.407-3.624-4.165-4.242M80.205 17.594c-3.916 0-6.869 3.316-6.869 7.418s3.2 7.417 7.53 7.417c3.311 0 5.13-1.602 5.13-1.602v-2.95s-2.013 1.826-4.91 1.826c-2.62 0-4.33-1.49-4.771-3.569H86.77c.028-.365.056-.759.056-1.124 0-4.1-2.815-7.416-6.621-7.416m-3.918 6.295c.359-2.08 1.739-3.597 3.917-3.597 2.151 0 3.447 1.518 3.78 3.597zM55.153 12l-1.04 1.834 1.04 1.835h2.078l1.04-1.835L57.231 12zM17.607 17.763v.003l-.004-.003-5.714 9.587-.028-9.587H8.584v.003l-.004-.003-5.692 9.552-.018-.56.028-8.992H0v14.5h2.897c.177-.31.621-1.066 1.191-2.037l4.932-8.277v10.314h2.87q0-.003.002-.005l.006.005 6.115-10.262v10.262h2.869v-14.5zM121.182 27.594l-.661.603a6.8 6.8 0 0 1-1.814 1.211c-.601.265-1.339.4-2.193.4a4.4 4.4 0 0 1-2.155-.552 4.2 4.2 0 0 1-1.607-1.563 4.26 4.26 0 0 1-.595-1.94q.934.292 1.774.492c.902.214 1.841.322 2.789.322.913 0 1.793-.153 2.613-.455.861-.316 1.574-.789 2.118-1.406.592-.67.892-1.49.892-2.43 0-.893-.26-1.71-.775-2.43-.495-.695-1.183-1.241-2.044-1.623a6.7 6.7 0 0 0-2.727-.554c-1.177 0-2.322.302-3.405.898-1.091.6-1.999 1.493-2.697 2.651-.703 1.165-1.058 2.566-1.058 4.162 0 1.431.342 2.693 1.018 3.75a6.56 6.56 0 0 0 2.64 2.388 7.5 7.5 0 0 0 3.374.79c1.105 0 2.109-.205 2.983-.61.839-.39 1.658-.94 2.434-1.637l.588-.528zm-8.709-4.253c.176-.515.428-.976.75-1.374a4.8 4.8 0 0 1 1.659-1.338 4.4 4.4 0 0 1 1.913-.454c.958 0 1.731.217 2.3.644.504.378.739.843.739 1.46 0 .354-.088.81-.771 1.209-.663.384-1.452.58-2.343.58-1.286-.002-2.711-.245-4.247-.727M49.412 13.633h-2.868v4.102h-3.652v2.557h3.652v11.942h2.868V20.292h3.67v-2.557h-3.67zM88.626 17.735h-.17v14.5h2.896V20.272h4.932v-2.557h-7.658z" fill="currentColor"/> </svg>

# Workshop 2

Welcome to the Unit 2 Skills Application workshop!

You are logged into an Ubuntu Linux VM acting as a cloud instance running a local cloud monitoring agent simulation (e.g. CloudWatch / Prometheus agent bridge).  
The instance is supposed to send host telemetry and custom application response metrics to a central monitoring endpoint.  
However, the agent is throwing authorisation errors in its log files, metrics are not appearing on the central dashboard, and no alerts fire when system load is artificially generated.  
Your task is to diagnose the configuration, fix authorisation and agent errors, restore metric flow, and set up an automated alert trigger.

---

### Access and Credentials

| Item | Detail |
| :--- | :--- |
| User |+++@lab.VirtualMachine({VIRTUAL_MACHINE_NAME}).Username+++| 
| Password |+++@lab.VirtualMachine({VIRTUAL_MACHINE_NAME}).Password+++| 

---

## Introduction

### Cloud Agent
The lab runs both a simple `cloud-agent` which collects host performance metrics.  
It then sends this data to the local `telemetry-server` which is a mocked server.  
The agent is configured by a configuration file found at `/etc/cloud-agent/config.json`.  

You can inspect the files for this at `/etc/cloud-agent`.  

This service is configured to run at boot, which you can check with `systemctl status cloud-agent`.

### Telemetry Server
The telemetry server simulates a server receiving telemetry data and also a webhook receiver from alter triggers.  

You can inspect the files for this at `/etc/telemetry-server`.  

This service is configured to run at boot, which you can check with `systemctl status telemetry-server`.

### `cloud-agent-ctl`
`cloud-agent-ctl` is a utility which allows you to test and validate the cloud agent configuration schema.  

This script is installed at `/usr/local/bin/cloud-agent-ctl`.

===

## Task 1: Diagnosing Background Agent Failures

Observability pipelines rely on local telemetry daemons running as background services across compute instances.  
When metrics stop appearing on central dashboards, DevOps engineers must systematically inspect local system process states and agent execution logs before making unverified configuration changes.

Your diagnosis begins by inspecting the operational status and error logs of the local `cloud-agent` service to identify why system telemetry is failing to reach the central monitoring endpoint.  

First, check the agent is running: `sudo systemctl status cloud-agent`.  
Note whether this is `active (running)`, `failed` or `inactive`).  

Next, inspect the log file for the agent service with `tail -n 25 /var/log/cloud-agent.log`.  
If the service is, or has been, running, then this command will output the last 25 lines from the log, appearing similar to:  

```
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
[ERROR] Network error connecting to telemetry endpoint: [Errno -2] Name or service not known
```

Finally, analyse what you have just discovered...
1. Is the service running?
1. What does the log file tell you?

<details>
	<summary>Analysis Summary</summary>
	<p>You should have observed that the <code>cloud-agent</code> process <strong>is</strong> running.</p>
	<p>Your log output tells you that, whilst the service is active, HTTP requests to the remove telemetry endpoint fail, as the endpoint is unknown.</p>
</details>

===

## Task 2: Fixing the config

As you've identified that the agent is running but has a configuration issue, it's time to correct this.  

This is where helper utilities can help. Therefore, run `cloud-agent-ctl -a validate` to check the config is valid.  
Your output will appear as follows:  

```
[*] Reading configuration file: /etc/cloud-agent/config.json

--- Configuration Validation Errors ---
  [!] Invalid API Key: Unconfigured placeholder or missing credential string.
  [!] Invalid Endpoint URL: 'https://monitoring.invalid-endpoint.com/v1/telemetry' is malformed or unresolvable.
  [!] Rule 'CPU_HIGH_NOISY': Missing or invalid 'runbook_url'. Every alert must link to an actionable runbook.
  [!] Rule 'CPU_HIGH_NOISY': 'evaluation_periods' is set to 1. SLO rules must use a minimum of 2 evaluation periods to prevent noisy alerts.

Result: VALIDATION FAILED
```

This identifies two separate issues, however you've only identified one through your checks!  
This isn't uncommon, and your CI should be set up to run scripts like this to identify all problems earlier for you.  

However, for the purpose of this exercise, let's first fix the connection error.  

Open `/etc/cloud-agent/config.json` with your preferred editor (you will require `sudo`).  
Update `telemetry.endpoint_url` to `http://localhost:8080/v1/telemetry`.  

Restart the service with `sudo systemctl restart cloud-agent` and once again check the log at `/var/log/cloud-agent.log`.  
Now that you've fixed the endpoint, the agent is able to connect the endpoint, but is unable to authenticate, logging `[ERROR] HTTP Error 403: Forbidden`.  

Following our earlier check with `cloud-agent-ctl`, this is actually expected!  
This time, reopen the configuration file and have a full read through.  
Can you see what's causing the authentication error, and are there any other issues?  

<details>
	<summary>Configuration Issues</summary>
	<p>There are two remaining configuration issues present:</p>
	<ol>
		<li><code>auth.api_key</code> contains a default string.</li>
		<li>The configured alert rule <code>CPU_HIGH_NOISY</code> is configured with a 1-second evaluation period, a low 50% CPU threshold, an unrouted webhook, and no runbook URL, creating conditions for severe alert fatigue!</li>
	</ol>
	<p>Hardcoded credential placeholders and unvalidated endpoint URLs often bypass initial code deployment checks. Using CLI validation utilities before restarting services prevents configuration drift from reaching production environments.</p>
</details>

===

## Task 3: Finalise the config

Following discovery of further issues, it's time to fully resolve the config file.  
Edit `/etc/cloud-agent/config.json` and update the following:  

* `auth.api_key`: `uk-devops-lab-auth-key-88942` (add the authentication token)
* `telemetry.flush_interval_seconds`: `3` (reduce the interval to allow faster telemetry POSTing)

This fixes the basic configuration, which you can confirm with `cloud-agent-ctl -a validate`, which should now output:  

```
[*] Reading configuration file: /etc/cloud-agent/config.json

--- Configuration Validation Errors ---
  [!] Rule 'CPU_HIGH_NOISY': Missing or invalid 'runbook_url'. Every alert must link to an actionable runbook.
  [!] Rule 'CPU_HIGH_NOISY': 'evaluation_periods' is set to 1. SLO rules must use a minimum of 2 evaluation periods to prevent noisy alerts.

Result: VALIDATION FAILED
```

Now you need to update the `CPU_HIGH_NOISY` alert to fix the noisy alert and incorporate the extra metadata that will make this useful!  
Edit the file once again and update the alert rule to appear as follows:  

```json
"alerts": [
  {
    "rule_id": "SLO_SUSTAINED_CPU_SATURATION",
    "metric_name": "cpu_utilization_percentage",
    "threshold": 80.0,
    "comparison": "GREATER_THAN",
    "evaluation_periods": 3,
    "period_seconds": 3,
    "severity": "CRITICAL",
    "target_webhook": "http://localhost:8080/webhook/pagerduty",
    "runbook_url": "https://wiki.internal.retailcorp.co.uk/runbooks/high-cpu-saturation"
  }
]

```

This replaces the origin noisy alert definition with a properly configured SLO-based rule that:

* triggers at a much higher CPU utlisation threshold
* triggers only after mulitple evaluations
* correctly sends the alert to a PagerDuty webhook (for on-call notifications)
* includes a direct link to the runbook documentation for this issue

Re-run `cloud-agent-ctl -a validate` and you should get the following output, confirming the config is far improved:  

```
[*] Reading configuration file: /etc/cloud-agent/config.json

[*] Auth Check: API key format valid.
[*] Endpoint Check: Target URL valid.
[*] Alert Hygiene Check: All rules contain valid SLO evaluation windows and runbook URLs.

Result: VALIDATION SUCCESSFUL - Configuration is ready for deployment.
```

===

## Task 4: Verifying Telemetry Ingestion

Now that you've corrected and validated the configuration, the local agent must be restarted.  
To do this, run `sudo systemctl restart cloud-agent`.  
Verify it's running with `sudo systemctl status cloud-agent`.  

Next, follow the agent log output to ensure you can see data being successfully sent to our mock server with `tail -f /var/log/cloud-agent.log`.  
You should see output similar to:  

```
[INFO] Successfully published 2 datapoints to endpoint.
[INFO] Successfully published 2 datapoints to endpoint.
[INFO] Successfully published 2 datapoints to endpoint.
[INFO] Successfully published 2 datapoints to endpoint.
```

Key items to note from this output, related to your configuration changes are:  

* the agent is able to connect to the server successfully
* the agent is sending metrics every 3 seconds

You can also check the telemetry server is receiving this data with `tail -n 25 /var/log/telemetry-server.log`.  
This should appear similar to, showing the metric data received from the agent:

```
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 6.38%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 6.25%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 3.16%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 14.29%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 11.83%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 4.3%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 12.94%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 9.3%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 6.74%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 8.99%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 4.08%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 13.33%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 3.03%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 2.13%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 5.38%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 0.0%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 14.12%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 9.89%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 3.03%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 0.0%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 5.26%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 17.65%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 0.0%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 1.02%
[INFO] [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 0.0%
```

===

## Task 5: Verifying Alerting

Now that the agent is successfully sending data, we need to stress our VM to trigger the alert!  
To do so, we'll use the pre-installed `stress` tool.  

For this exercise, ensure you will need to have **three** terminal windows open:  

The first should run `tail -f /var/log/cloud-agent.log` to monitor the ongoing log output from your agent.  
The second should run `tail -f /var/log/telemetry-server.log` to monitor the ongoing log output from the server.  

Once those are running, run `stress --cpu 2 --timeout 30s` in the third terminal.  
(This command launches 2 processes calculating the `sqrt()` of a random number acquired with `rand()` over 30 seconds, which should be sufficient to generate CPU load above 80% on your VM.)  

Assuming the tool has generated enough _stress_ on your VM, your `cloud-agent` log output should appear similar to:  

```
[INFO] Successfully published 2 datapoints to endpoint.
[INFO] Successfully published 2 datapoints to endpoint.
[WARNING] ALERT BREACH: SLO_SUSTAINED_CPU_SATURATION triggered! Current CPU: 90.91%
[INFO] Notification payload sent to webhook: http://localhost:8080/webhook/pagerduty
[INFO] Successfully published 2 datapoints to endpoint.
[WARNING] ALERT BREACH: SLO_SUSTAINED_CPU_SATURATION triggered! Current CPU: 100.0%
[INFO] Notification payload sent to webhook: http://localhost:8080/webhook/pagerduty
[INFO] Successfully published 2 datapoints to endpoint.
[WARNING] ALERT BREACH: SLO_SUSTAINED_CPU_SATURATION triggered! Current CPU: 100.0%
[INFO] Notification payload sent to webhook: http://localhost:8080/webhook/pagerduty
[INFO] Successfully published 2 datapoints to endpoint.
[WARNING] ALERT BREACH: SLO_SUSTAINED_CPU_SATURATION triggered! Current CPU: 100.0%
[INFO] Notification payload sent to webhook: http://localhost:8080/webhook/pagerduty
[INFO] Successfully published 2 datapoints to endpoint.
[WARNING] ALERT BREACH: SLO_SUSTAINED_CPU_SATURATION triggered! Current CPU: 94.74%
[INFO] Notification payload sent to webhook: http://localhost:8080/webhook/pagerduty
[INFO] Successfully published 2 datapoints to endpoint.
[WARNING] ALERT BREACH: SLO_SUSTAINED_CPU_SATURATION triggered! Current CPU: 100.0%
[INFO] Notification payload sent to webhook: http://localhost:8080/webhook/pagerduty
[INFO] Successfully published 2 datapoints to endpoint.
[INFO] Successfully published 2 datapoints to endpoint.
```

This output shows that the alert was triggered multiple times as alert threshold was exceeded.  

Similarly, in the log output of the `telemetry-server`, you should see an entry similar to:  

```
[INFO]: [MOCK_SERVER] HTTP 200 OK: Ingested telemetry from agent 'vm-uk-prod-web-01' -> CPU: 100.0%
[INFO]: =================== INCIDENT WEBHOOK RECEIVED ===================
[INFO]:  Event Type:    ALERT_TRIGGERED
[INFO]:  Rule ID:       SLO_SUSTAINED_CPU_SATURATION
[INFO]:  Severity:      CRITICAL
[INFO]:  Current Value: 100.0%
[INFO]:  Runbook URL:   https://wiki.internal.retailcorp.co.uk/runbooks/high-cpu-saturation
[INFO]: =================================================================
```

This output shows that the webhook in our mock server has been invoked by the agent due to the alert rule being triggered.  
You may well see multiple entries similar to this, coinciding with the number of `ALERT BREACH` items from the `cloud-agent` log file.  

This may seem excessive and that it would cause multiple alerts to be sent to the on-call user.  
However, from a system perspective, this is completely normal!  

The alerting system needs to continue to receive this data, but the action it takes is configured separately.  
For example, PagerDuty may be configured to wait for 1 minute of consecutive triggers before it takes an action.  
Similarly, once the action has been triggered, it may be configured to re-take the action only every 5 consecutive minutes (unless silenced).  
This prevents alert fatigue but also ensures that the on-call user _is_ notified that there is an ongoing problem!
