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

# Workshop 1

Welcome to the Unit 1 Skills Application workshop!

You are logged into an Ubuntu Linux server hosting a web stack.  
A junior platform engineer attempted to set up host monitoring using `node_exporter` and Prometheus.  
However, the host metric dashboard in Grafana is completely blank, Prometheus reports the target host as `DOWN`, and system metrics are not being monitored!  
You must investigate the configuration, identify the root causes, restore metric scraping, and confirm data ingestion.

---

### Access and Credentials

| Item | Detail |
| :--- | :--- |
| User |+++@lab.VirtualMachine({VIRTUAL_MACHINE_NAME}).Username+++| 
| Password |+++@lab.VirtualMachine({VIRTUAL_MACHINE_NAME}).Password+++| 

---

## Introduction

When observability dashboards go dark, novice engineers often jump straight into altering cloud firewalls or complex central database configurations.  
As a DevOps engineer, your first troubleshooting principle is to verify host process health locally.  
If the telemetry daemon itself is stopped, crashing, or misbound, no amount of upstream troubleshooting will resolve the missing metrics.  

This task is based around the locally installed Prometheus server and an associated `node_exporter`, which presents metrics of the host on a scrape endpoint.

===

## Task 1: Investigating Exporter Service Operational Status

First we need to determine the status of the node exporter service (this is set to run automatically on boot).  
If this does not run, any scraping activity will fail as the endpoint is unavailable.  
To check, run `systemctl status prometheus-node-exporter.service`.  
Your output should appear similar to:  

```
prometheus-node-exporter.service - Prometheus exporter for machine metrics
     Loaded: loaded (/usr/lib/systemd/system/prometheus-node-exporter.service; enabled; preset: enabled)
     Active: active (running) since Wed 2026-10-07 15:01:25 BST; 13min ago
       Docs: https://github.com/prometheus/node_exporter
   Main PID: 8180 (prometheus-node)
      Tasks: 6 (limit: 3453)
     Memory: 9.6M (peak: 10.7M)
        CPU: 177ms
     CGroup: /system.slice/prometheus-node-exporter.service
             └─8180 /usr/bin/prometheus-node-exporter --web.listen-address=127.0.0.1:9100
```

Check the `Active` status line and process startup parameters, specifically the `web.listen-address`.  

<details>
  <summary><strong>What does the output tell you?</strong></summary>
  <ul>
    <li><code>Active</code> shows <code>active (running)</code>, which means the process is running correctly.</li>
    <li>The run parameter is set to <code>--web.listen-address=127.0.0.1:9100</code>, meaning the node exporter is accessible via 127.0.0.1 on port 9100.</li>
  </ul>
  <p>In summary, it's running fine!</p>
</details>

---

Next, let's check recent system logs to confirm there are no startup permission errors or crash loops.  
Run `sudo journalctl -u prometheus-node-exporter.service -n 20 --no-pager`.  
Your output should appear similar to:

```
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=pressure
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=rapl
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=schedstat
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=selinux
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=sockstat
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=softnet
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=stat
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=systemd
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=tapestats
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=textfile
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=thermal_zone
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=time
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=timex
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=udp_queues
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=uname
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=vmstat
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=xfs
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.020Z caller=node_exporter.go:117 level=info collector=zfs
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.021Z caller=tls_config.go:313 level=info msg="Listening on" address=127.0.0.1:9100
prometheus-node-exporter[8180]: ts=2026-10-07T14:01:25.021Z caller=tls_config.go:316 level=info msg="TLS is disabled." http2=false address=127.0.0.1:9100
```

Looking at the log output, does anything look out of place?

<details>
  <summary>Show the answer...</summary>
  <p>If similar to the example output, then no!</p>
  <p>There is no evidence of errors or crashes, and <code>msg="Listening on" address=127.0.0.1:9100</code> confirms the node exporter is listening correctly.</p>
</details>

---

Lastly, let's ensure there is a process listening on the 9100 port on this host!  
Run `sudo ss -tulpn | grep 9100`.  
Your output should appear similar to:

```
tcp   LISTEN 0      4096       127.0.0.1:9100       0.0.0.0:*    users:(("prometheus-node",pid=8180,fd=3))
```

This proves the process is running correctly, and listening for traffic from any source on port 9100 on the local host.  

In summary, from all these checks, the node exporter is running correctly and as expected, which you've now confirmed!

===

## Task 2: Testing Local Exporter Endpoint Connectivity

As we've now established the node exporter is correctly running, we should next check connectivity to it.  
To do so, simply run `curl -is http://localhost:9100/metrics`.  
You should see quite a dump from this!  

Due to its length, let's make it easier to read by piping the output through `head`: `curl -is http://localhost:9100/metrics | head -n 30`.  
Your output should now just show the initial 30 lines received, something similar to:  

```
HTTP/1.1 200 OK
Content-Type: text/plain; version=0.0.4; charset=utf-8; escaping=values
Date: Wed, 07 Oct 2026 14:40:38 GMT
Transfer-Encoding: chunked

# HELP apt_autoremove_pending Apt packages pending autoremoval.
# TYPE apt_autoremove_pending gauge
apt_autoremove_pending 9
# HELP apt_package_cache_timestamp_seconds Apt update last run time.
# TYPE apt_package_cache_timestamp_seconds gauge
apt_package_cache_timestamp_seconds 1.7913816283124173e+09
# HELP apt_upgrades_held Apt packages pending updates but held back.
# TYPE apt_upgrades_held gauge
apt_upgrades_held{arch="all",origin="Ubuntu:noble/noble-security,Ubuntu:noble/noble-updates"} 2
apt_upgrades_held{arch="all",origin="Ubuntu:noble/noble-updates"} 1
apt_upgrades_held{arch="amd64",origin="Ubuntu:noble/noble-security"} 5
apt_upgrades_held{arch="amd64",origin="Ubuntu:noble/noble-security,Ubuntu:noble/noble-updates"} 10
apt_upgrades_held{arch="amd64",origin="Ubuntu:noble/noble-updates"} 14
# HELP go_gc_duration_seconds A summary of the pause duration of garbage collection cycles.
# TYPE go_gc_duration_seconds summary
go_gc_duration_seconds{quantile="0"} 1.6507e-05
go_gc_duration_seconds{quantile="0.25"} 2.5825e-05
go_gc_duration_seconds{quantile="0.5"} 4.3314e-05
go_gc_duration_seconds{quantile="0.75"} 7.0278e-05
go_gc_duration_seconds{quantile="1"} 0.000160191
go_gc_duration_seconds_sum 0.002181301
go_gc_duration_seconds_count 38
# HELP go_goroutines Number of goroutines that currently exist.
# TYPE go_goroutines gauge
go_goroutines 7
```

The first line is a `HTTP/1.1 200 OK` response, confirming we've made a successful request.  
Within the wider output you will see the standard Prometheus metric declarations (e.g. `# HELP` and `# TYPE` descriptors alongside metric names like `go_gc_duration_seconds`).  
These are the metrics that were published at the time of execution by the node exporter, which a scraper would ingest when it pulls.  
If you were to rerun the same `curl` command, you should notice that various values change!  

To summarise, we've now confirmed that:  

* the node exporter is running correct
* it is listening on `127.0.0.1:9100`
* it is presenting telemetry data when the `/metrics` endpoint is queried

===

## Task 3: Inspecting and Diagnosing Prometheus Scraper Configuration

As we've established the error is not with the node exporter, we can move onto the scraper, in this case, Prometheus.  
First, inspect it's configuration file with `less /etc/prometheus/prometheus.yml`.  

Does anything jump out at you?  

<details>
  <summary><strong>Hint:</strong></summary>
  <p>Recall from the previous tasks that the node exporter is listening on `127.0.0.1:9100`!</p>
</details>

We can also check in the configuration file is valid by running: `promtool check config /etc/prometheus/prometheus.yml`.  
Running this now will give you the following output:  

```
Checking /etc/prometheus/prometheus.yml
 SUCCESS: /etc/prometheus/prometheus.yml is valid prometheus config file syntax
```

So apparently the configuration is valid.  
However, this tool only checks the _syntax_ is correct, not that the configured values are!  
Therefore, whilst this has value to quickly catch syntax errors, it isn't overly useful for _invalid_ configuration.

---

Time to dig deeper!  

Through your assessment of the config file, you should have noted that the `scrape_configs` section has an entry for `node_exporter` which appears as:  

```yaml
- job_name: "node_exporter"
  scrape_interval: 5s
  static_configs:
    - targets: ["10.0.0.5:9100"]
      labels:
        environment: "production"
        tier: "infrastructure"
```

This is a statically declared target, with the `scrape_interval` denoting how frequently telemetry data will be fetched, and where from.  
In this instance, it is attempting to fetch from `10.0.0.5:9100`, **NOT** `127.0.0.1:9100`!

===

## Task 4: Correcting Target Definitions

Let's correct the configuation file and ensure that everthing then runs as expected.  
Before you do, run the `verify.sh` script.  
This is a small helper script to run all the validation steps we've previously perfomed in a nice wrapper.  
Based on the current configuration, it should output as follows:  

```
==================================================================
 Starting Unit 1 Workshop Verification Assessment
==================================================================
[TEST 1] Checking node_exporter systemd service... PASS
[TEST 2] Testing HTTP connectivity to http://127.0.0.1:9100/metrics... PASS (HTTP 200 OK)
[TEST 3] Validating /etc/prometheus/prometheus.yml using promtool... PASS
[TEST 4] Verifying node_exporter target health status in Prometheus... FAIL (Target status: down)
         Hint: Ensure target endpoint in prometheus.yml is set to 127.0.0.1:9100 or localhost:9100.
```

First, let's fix the configuration file.  
Open `/etc/prometheus/prometheus.yml` in an editor of your choice (you will need to use `sudo` for this, e.g. `sudo vim ...`).  
Correct the scrape config for the `node_exporter` so it appears as follows:  

```yaml
- job_name: "node_exporter"
  scrape_interval: 5s
  static_configs:
    - targets: ["127.0.0.1:9100"]
      labels:
        environment: "production"
        tier: "infrastructure"
```

Use `promtool` to ensure there are no syntax errors: `promtool check config /etc/prometheus/prometheus.yml`.  

Now re-run the `verify.sh` script - you should observe that it fails as before.  
This is because we've yet to reload the configuration file into Prometheus, so let's do that now: `sudo systemctl reload prometheus`.  
**N.B.** A `reload` rather than `restart` simply instructs the service to re-ingest it's configuration, making this _zero-downtime_!  

Wait a moment for the configuration to take effect.  
You can check this via the command line by running  `curl -s http://127.0.0.1:9090/api/v1/targets | jq '.data.activeTargets[] | select(.discoveredLabels.job=="node_exporter") | {job: .discoveredLabels.job, health: .health, endpoint: .scrapeUrl}'` and await for `health` to be `up`:  

```json
{
  "job": "node_exporter",
  "health": "up",
  "endpoint": "http://127.0.0.1:9100/metrics"
}
```

Now re-run `verify.sh`. Your output should now appear similar to:  

```
==================================================================
 Starting Unit 1 Workshop Verification Assessment
==================================================================
[TEST 1] Checking node_exporter systemd service... PASS
[TEST 2] Testing HTTP connectivity to http://127.0.0.1:9100/metrics... PASS (HTTP 200 OK)
[TEST 3] Validating /etc/prometheus/prometheus.yml using promtool... PASS
[TEST 4] Verifying node_exporter target health status in Prometheus... PASS (Target status: UP)
[TEST 5] Confirming time-series metric ingestion (node_cpu_seconds_total)... PASS (16 time-series streams returning metrics)
==================================================================
SUCCESS: All Unit 1 Workshop requirements successfully verified!
==================================================================
```

Congratulations, your monitoring setup is now running as expected!

===

## Task 5: Confirming Active Time-Series Metric Ingestion via PromQL

This is a bonus task, just to introduce you to a couple of basic metrics you will regularly come across.  
You'll receive these by running PromQL queries against Prometheus, which will also further confirm that the metrics being exposed by the node exporter are being scraped _into_ Prometheus correctly.

---

First, run `curl -G -s 'http://127.0.0.1:9090/api/v1/query' --data-urlencode 'query=node_cpu_seconds_total' | jq .` to get our CPU metrics.  
Your output should appear similar to (the below is truncated, yours will be longer!):

```json
{
  "status": "success",
  "data": {
    "resultType": "vector",
    "result": [
      {
        "metric": {
          "__name__": "node_cpu_seconds_total",
          "cpu": "0",
          "environment": "production",
          "instance": "127.0.0.1:9100",
          "job": "node_exporter",
          "mode": "idle",
          "tier": "infrastructure"
        },
        "value": [
          1791385639.048,
          "4995.11"
        ]
      },
      {
        "metric": {
          "__name__": "node_cpu_seconds_total",
          "cpu": "0",
          "environment": "production",
          "instance": "127.0.0.1:9100",
          "job": "node_exporter",
          "mode": "iowait",
          "tier": "infrastructure"
        },
        "value": [
          1791385639.048,
          "5.55"
        ]
      }
    ]
  }
}
```

For this output:

* `"status": "success"` confirms that the query was successfuly
* the `result` array contains one or more `metric`
* within each `metric`, we can identify that as coming from the `node_exporter` via the `job` label
* we can also confirm these metrics pertain to `production` based on the `environment` label we've assigned the `node_exporter` starget in `prometheus.yml`

---

Let's try another, for memory metrics...  
Run `curl -G -s 'http://localhost:9090/api/v1/query' --data-urlencode 'query=node_memory_MemAvailable_bytes' | jq .data.result[0]`.  
This command filters out just the first result metric via `jq .data.result[0]`, so will appear as:  

```json
{
  "metric": {
    "__name__": "node_memory_MemAvailable_bytes",
    "environment": "production",
    "instance": "127.0.0.1:9100",
    "job": "node_exporter",
    "tier": "infrastructure"
  },
  "value": [
    1791385852.957,
    "2139222016"
  ]
}
```

Assuming you received a similar result, you've confirmed a successful query, and that we have the point-in-time value for available memory.
