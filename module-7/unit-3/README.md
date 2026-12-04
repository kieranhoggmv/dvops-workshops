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

# Workshop 3

___

### Access and Credentials

| Item | Detail |
| :--- | :--- |
| User |+++@lab.VirtualMachine({VIRTUAL_MACHINE_NAME}).Username+++| 
| Password |+++@lab.VirtualMachine({VIRTUAL_MACHINE_NAME}).Password+++| 

___

## Scenario

You are logged into an Ubuntu VM where a web application is reporting intermittent failures and the development team reports that logs are not appearing in the central log file (`/var/log/app-consolidated.log`).  
Upon initial inspection, the Fluent Bit logging agent service is continually crashing due to permission errors and a regex schema mismatch, while the raw log file on disk is consuming excessive space due to unrotated debug output.  

Your task is to resolve the logging pipeline failures, configure proper log rotation, and identify the application error causing user service disruptions.

===

## Prep: Familiarisation

Before you begin, familiarise yourself with (and check) the processes on the machine.  
The following files are for you to consider:  

* `/etc/fluent-bit/fluent-bit.conf`: the configuration for the Fluent Bit pipeline
* `/opt/app.py`: the Python-based web application
* `/var/log/app-consolidated.log`: the centralised consolidated log file
* `/var/log/app/output.log`: output logs from the web application

Also ensure that both the python application and fluent bit are actively running with:  
```
sudo systemctl status python-app
sudo systemctl status fluent-bit
```

There are also two key user accounts being used in the machine:  

* `appuser`: the user for the running web application, who is a member of the `applogs` user group
* `fluentbit`: the user and group for the Fluent Bit process

===

## Task 1: Triage and Diagnostics

When entering an active operational incident where application dashboards are blank or telemetry is missing, your first task as a DevOps engineer is methodical triage.  
Rather than guessing or making random changes to configuration files, you must inspect system logs to establish an evidence-based diagnosis.  

First, double check that Fluent Bit is actively running with `sudo systemctl status fluent-bit`.  
Your output should look as follows, showing that the process is running:  

```
● fluent-bit.service - Fluent Bit
     Loaded: loaded (/usr/lib/systemd/system/fluent-bit.service; enabled; preset: enabled)
    Drop-In: /etc/systemd/system/fluent-bit.service.d
             └─override.conf
     Active: active (running)
```

Next, inspect the recent journal entries for the process by running `sudo journalctl -u fluent-bit --no-pager`.  
This should present an output similar to:  

```
[ info] [fluent bit] version=5.1.4, commit=, pid=1281
[ info] [storage] ver=1.5.4, type=memory, sync=normal, checksum=off, max_chunks_up=128
[ info] [simd    ] SSE2
[ info] [cmetrics] version=2.2.5
[ info] [ctraces ] version=0.7.3
[ info] [input:tail:tail.0] initializing
[ info] [input:tail:tail.0] storage_strategy='memory' (memory only)
[error] [input:tail:tail.0] parser 'regex_app' is not registered
[error] [/tmp/fluent-bit/plugins/in_tail/tail_file.c:1419 errno=13] Permission denied
[error] [input:tail:tail.0] cannot open /var/log/app/output.log
[ info] [output:file:file.0] worker #0 started
[ info] [sp] stream processor started
[ info] [engine] Shutdown Grace Period=5, Shutdown Input Grace Period=2
[error] [/tmp/fluent-bit/plugins/in_tail/tail_file.c:1419 errno=13] Permission denied
[error] [input:tail:tail.0] cannot open /var/log/app/output.log
```

What do can you determine from this output?

<details>
  <summary>Output Assessment</summary>
  <p>There are two key errors you can determine:</p>
  <ul>
    <li>There is an invalid parser specified: <code>[error] [input:tail:tail.0] parser 'regex_app' is not registered</code></li>
    <li>Fluent Bit is unable to open the target source log file: <code>[error] [/tmp/fluent-bit/plugins/in_tail/tail_file.c:1419 errno=13] Permission denied</code> and <code>[error] [input:tail:tail.0] cannot open /var/log/app/output.log</code></li>
  </ul>
</details>

===

# Task 2: Fixing Permissions

In production environments, log collection daemons run under dedicated, unprivileged service accounts (such as `fluentbit`) to minimise security risks.  
If an application writes its log files with overly restrictive mode masks (e.g. file mode `0600` owned exclusively by `appuser`), unprivileged collection daemons cannot read the stream.  
Bypassing permission restrictions by running the logging agent as the privileged root user violates core platform security standards.  

Your first fix is to correct permissions to ensure that Fluent Bit can access the application logs at `/var/log/app/output`.  
First, inspect the existing file ownership and permission bits of the application log file with `ls -ld /var/log/app/output.log`.  
This will appear as:  
```
-rw------- 1 appuser applogs 108812 Oct 19 12:21 /var/log/app/output.log
```

Breaking this down, you can determine that:  

* `-rw-------` denotes permissions of `600`, meaning only the owning _user_ can read and write to the file
* `appuser` is the owning **user**
* `applogs` is the owning **group**

Our next step is to verify the running user/group of the `fluent-bit` process.  
To do so, run `ps -axo uname:16,command | grep fluent-bit` (this command searches all running processes and outputs the username in the first column, and process command in the second).  
In your output, you should see the `fluent-bit` process running as the `fluentbit` user:  

```
fluentbit        /opt/fluent-bit/bin/fluent-bit -c //etc/fluent-bit/fluent-bit.conf
```

Next, check the current user groups for the `fluentbit` user with `id fluentbit`.  
This will appear similar to `uid=994(fluentbit) gid=982(fluentbit) groups=982(fluentbit)` which shows the user is a member of just its own group.  

---

We now know that there are two problems:  

1. the `fluentbit` user is not a member of the `applogs` group that owns `/var/log/app/output.log`
1. the `applogs` group has no permissions over `output.log`

First, add `fluentbit` to the `applogs` user group with `sudo usermod -aG applogs fluentbit`.  
Re-run `id fluentbit` to confirm you can now see it as a member of the group: `uid=994(fluentbit) gid=982(fluentbit) groups=982(fluentbit),1001(applogs)`.  

Next, ensure the `applogs` group has permission to at least read the `output.log` file.  
Run `sudo chmod 0644 /var/log/app/output.log` to do so, then verify with `ls -ld /var/log/app/output.log`.  
The output will now appear as `-rw-r--r-- 1 appuser applogs 165200 Oct 19 12:32 /var/log/app/output.log` which shows read access has been granted to the group.  

Now re-check the recent journal entries for the process by running `sudo journalctl -u fluent-bit -n 10 --no-pager`.  
If all is working correctly, you should now see an entry similar to:  

```
[ info] [input:tail:tail.0] inotify_fs_add(): inode=918829 watch_fd=1 name=/var/log/app/output.log
```

This confirms that Fluent Bit is now correctly watching the log file for data!  
If you view the consolidated log with `tail -n 10 /var/log/app-consolidated.log` you can see it is now being written to:  

```
{"log":"{\"timestamp\": \"2026-10-19T11:43:42.802661+00:00\", \"level\": \"INFO\", \"service\": \"checkout-service\", \"status\": 200, \"message\": \"Payment processed successfully\"}"}
{"log":"{\"timestamp\": \"2026-10-19T11:43:44.803756+00:00\", \"level\": \"ERROR\", \"service\": \"checkout-service\", \"status\": 500, \"message\": \"FATAL: Database connection pool exhausted at max_connections=16\"}"}
{"log":"{\"timestamp\": \"2026-10-19T11:43:46.814657+00:00\", \"level\": \"INFO\", \"service\": \"checkout-service\", \"status\": 200, \"message\": \"Payment processed successfully\"}"}
{"log":"{\"timestamp\": \"2026-10-19T11:43:48.820211+00:00\", \"level\": \"INFO\", \"service\": \"checkout-service\", \"status\": 200, \"message\": \"Payment processed successfully\"}"}
{"log":"{\"timestamp\": \"2026-10-19T11:43:50.821620+00:00\", \"level\": \"INFO\", \"service\": \"checkout-service\", \"status\": 200, \"message\": \"Payment processed successfully\"}"}
{"log":"{\"timestamp\": \"2026-10-19T11:43:52.824619+00:00\", \"level\": \"ERROR\", \"service\": \"checkout-service\", \"status\": 500, \"message\": \"FATAL: Database connection pool exhausted at max_connections=16\"}"}
{"log":"{\"timestamp\": \"2026-10-19T11:43:54.829479+00:00\", \"level\": \"INFO\", \"service\": \"checkout-service\", \"status\": 200, \"message\": \"Payment processed successfully\"}"}
{"log":"{\"timestamp\": \"2026-10-19T11:43:56.831199+00:00\", \"level\": \"INFO\", \"service\": \"checkout-service\", \"status\": 200, \"message\": \"Payment processed successfully\"}"}
{"log":"{\"timestamp\": \"2026-10-19T11:43:58.832361+00:00\", \"level\": \"ERROR\", \"service\": \"checkout-service\", \"status\": 500, \"message\": \"FATAL: Database connection pool exhausted at max_connections=16\"}"}
{"log":"{\"timestamp\": \"2026-10-19T11:44:00.836035+00:00\", \"level\": \"INFO\", \"service\": \"checkout-service\", \"status\": 200, \"message\": \"Payment processed successfully\"}"}
```

However, as there is an invalid `regex_app` parser specified, Fluent Bit is falling back to simply using the `log` key in the above output.  
Whilst this means there is no data loss, the logs themselves aren't being correctly parsed and would likely cause silent failures in downstream software that expects more structued output.  
To demonstrate this, run `tail -n 10 /var/log/app-consolidated.log | jq 'select(.status == 200)'`.  
This simply outputs nothing, as we are unable to correctly parse the output as JSON, since only the `log` key is actually present and the remaining log entry is serialized!

===

## Task 3: Correcting the Configuration

Whilst you've fixed Fluent Bit's ability to read the application log, you've also established that the pipeline isn't correctly processing the log entries due to the invalid parser.  
Centralised log collection relies on accurate parsing rules to convert application output into indexed, searchable fields.  
While legacy systems frequently parsed raw text using fragile regular expressions, modern microservices emit native JSON records which are then expected by downstream services.  

Here, you'll correct the configuration to ensure that the consolidated output is correct.  

To do so, edit the Fluent Bit config file at `/etc/fluent-bit/fluent-bit.conf`.  
Within the `[INPUT]` section, correct the `Parser` entry to use `json` and save the file.  

Restart the process with `sudo systemctl restart fluent-bit`.  
Now re-inspect the conslidated log with `tail -n 10 /var/log/app-consolidated.log`.  
The output should now appear as structured JSON:  

```
{"timestamp":"2026-10-19T11:56:39.914808+00:00","level":"INFO","service":"checkout-service","status":200,"message":"Payment processed successfully"}
{"timestamp":"2026-10-19T11:56:41.917707+00:00","level":"ERROR","service":"checkout-service","status":500,"message":"FATAL: Database connection pool exhausted at max_connections=16"}
{"timestamp":"2026-10-19T11:56:43.919804+00:00","level":"INFO","service":"checkout-service","status":200,"message":"Payment processed successfully"}
{"timestamp":"2026-10-19T11:56:45.920098+00:00","level":"INFO","service":"checkout-service","status":200,"message":"Payment processed successfully"}
{"timestamp":"2026-10-19T11:56:47.921087+00:00","level":"INFO","service":"checkout-service","status":200,"message":"Payment processed successfully"}
{"timestamp":"2026-10-19T11:56:49.922169+00:00","level":"INFO","service":"checkout-service","status":200,"message":"Payment processed successfully"}
{"timestamp":"2026-10-19T11:56:51.923216+00:00","level":"INFO","service":"checkout-service","status":200,"message":"Payment processed successfully"}
{"timestamp":"2026-10-19T11:56:53.924878+00:00","level":"INFO","service":"checkout-service","status":200,"message":"Payment processed successfully"}
{"timestamp":"2026-10-19T11:56:55.925329+00:00","level":"INFO","service":"checkout-service","status":200,"message":"Payment processed successfully"}
{"timestamp":"2026-10-19T11:56:57.926820+00:00","level":"INFO","service":"checkout-service","status":200,"message":"Payment processed successfully"}
```

Re-running `tail -n 10 /var/log/app-consolidated.log | jq 'select(.status == 200)'` to parse this output will now work correctly, and present similar to:  

```
{
  "timestamp": "2026-10-19T13:01:46.657271+00:00",
  "level": "INFO",
  "service": "checkout-service",
  "status": 200,
  "latency_ms": 137,
  "message": "Payment processed successfully"
}
{
  "timestamp": "2026-10-19T13:01:50.749004+00:00",
  "level": "INFO",
  "service": "checkout-service",
  "status": 200,
  "latency_ms": 88,
  "message": "Payment processed successfully"
}
```

===

# Task 4: Further Configuration Updates

Now that Fluent Bit is working correctly, there are some quality of life changes to make to its configuration.  
Once again open `/etc/fluent-bit/fluent-bit.conf` for editing and make the following changes:  

1. In the `[SERVICE]` section, add a new item: `Storage.path /var/log/fluentbit/buffer`
1. In the `[INPUT]` section, replace `Buffer_Max_Size  50k` with `Storage.type filesystem`
1. In the `[OUTPUT]` section, add a new item: `Retry_Limit 5`

Save the file and restart Fluent Bit with `sudo systemctl restart fluent-bit`.  
Ensure the application is running correctly by checking `systemctl status` and `journalctl`.  

<details>
  <summary>Having determined <code>fluent-bit</code> is running correctly, what do you think these changes do?</summary>
  <p>The changes you have just made address two additional core telemetry vulnerabilities:</p>
  <ul>
    <li>Volatile Memory Buffering</li>
    <li>Unmanaged Delivery Retries</li>
  </ul>

  <p>
    <strong>Volatile Memory Buffering</strong><br />
    The original config used <code>Buffer_Max_Size</code> which is purely in-memory queuing, and in-memory buffers are volatile and strictly capped by host RAM limits.<br />
    If downstream ingestion slows down during a high-traffic burst (backpressure), an in-memory buffer saturates within seconds and, once full, the daemon enforces a drop policy, silently discarding critical error traces.<br />
    Configuring <code>Storage.type filesystem</code> directs Fluent Bit to offload incoming log chunks to persistent host storage on <code>/var/log/fluentbit/buffer</code> as configured by <code>Storage.path</code> (which you can now check with <code>ls -lR/var/log/fluentbit/buffer</code>.<br />
    This ensures that even if central collection endpoints stall, telemetry is preserved locally on disk and retransmitted once connectivity recovers.
  </p>

  <p>
    <strong>Unmanaged Delivery Retries</strong><br />
    The original config lacked a <code>Retry_Limit</code> which determines retrying log shipping attempts.<br />
    When output destinations encounter I/O blocks or transient network timeouts, unmanaged daemons either drop packets immediately or retry indefinitely, creating memory leaks.<br />
    Defining <code>Retry_Limit 5</code> establishes a bounded exponential backoff policy.<br />
    The agent now attempts to flush queued chunks <strong>up to five times</strong> before quarantine, striking an operational balance between delivery reliability and host resource protection.
  </p>
</details>

===

## Task 5: Enriching Log Data

With the telemetry pipeline restored, you can now investigate the intermittent checkout failures reported by users.  
Modern distributed microservice architectures rely on end-to-end service troubleshooting, using Correlation IDs (`trace_id`) to track requests across service boundaries and shared dashboards to avoid cross-team finger-pointing.  
You've already started this process in previous tasks when verifying log output using the JSON log parsing tool `jq`.  
Here, you will use `jq` to query the consolidated log stream, isolate `HTTP 500` error entries, and extract the exact database exception causing the service disruption.  

To begin, re-query the the consolidated log file to find any entries with a HTTP 500 status code: `tail -n10 /var/log/app-consolidated.log | jq 'select(.status == 500)'`.  
You should see at least a single output, similar to:  

```
{
  "timestamp": "2026-10-19T13:06:55.137009+00:00",
  "level": "ERROR",
  "service": "checkout-service",
  "status": 500,
  "message": "FATAL: Database connection pool exhausted at max_connections=16"
}

```

This provides some information, but not much.  
In order to make this far more useful, we need to update the underlying application to enrich the logging by adding a:  

* unique `trace_id` (used to track requests across boundaries)
* new `error_code` value to represent the type of error this represents
* `context` block to provide additional metadata, useful for debugging
* `remediation_hint` to suggest how to fix/alleviate the problem

To do this, edit `/opt/app.py` (the Python web application).  
First, add a new `import uuid` which will be used to create the `trace_id`.  
Next, within the loop, add `trace_id = f"trace-{uuid.uuid4().hex[:8]}"`.  
Finally, update the `error_payload` to appear as follows:  
```python
error_payload = {
    "timestamp": timestamp,
    "level": "ERROR",
    "service": "checkout-service",
    "trace_id": trace_id,
    "status": 500,
    "error_code": "DB_POOL_EXHAUSTED",
    "message": "FATAL: Database connection pool exhausted at max_connections=16",
    "context": {
        "active_connections": 16,
        "max_connections": 16,
        "connection_timeout_ms": 5000,
        "target_host": "db-primary.internal"
    },
    "remediation_hint": "Inspect database connection pool limits or slow queries holding locks."
}
```

Save the file, and restart the service with `sudo systemctl restart python-app`.  
Ensure this is running via `systemctl status`, then re-inspect the log for HTTP 500 errors with `tail -n10 /var/log/app-consolidated.log | jq 'select(.status == 500)'`.  
Your output should now appear similar to:  

```
{
  "timestamp": "2026-10-19T13:18:50.476739+00:00",
  "level": "ERROR",
  "service": "checkout-service",
  "trace_id": "trace-4b55afbe",
  "status": 500,
  "error_code": "DB_POOL_EXHAUSTED",
  "message": "FATAL: Database connection pool exhausted at max_connections=16",
  "context": {
    "active_connections": 16,
    "max_connections": 16,
    "connection_timeout_ms": 5000,
    "target_host": "db-primary.internal"
  },
  "remediation_hint": "Inspect database connection pool limits or slow queries holding locks."
}
```

This output is now far more useful!  
It provides far more context information that would enable you to identify and fix the underlying error quickly.

===

## Task 6: Log Rotation

One final system enhancement is to implement log rotation.  
As described in the scenario, the raw log file on disk is consuming excessive space due to unrotated debug output.  

Whilst that might not be the case in this VM (since the process has barely been running), you can observe the log continually increasing in size!  
Run `watch -n.5 ls -lh /var/log/app/output.log` and observe the output for a moment.  
It will appear as follows:  

```
-rw-r--r-- 1 appuser applogs 608K Oct 19 13:24 /var/log/app/output.log
```

As you monitor this, you should see the log file size increasing by ~1K every 1-2 seconds.  
This might not be excessive, just imagine if it was left running for weeks or months, or was logging more than just our basic example...  
Eventually excessive disk space would be used which would slow down the system, or even cause it to crash!  

The solution then is to "rotate" this log file, meaning at a defined time, the active log will be replaced by an empty file, with the original being archived (depending on configuration).  

To do this is in our example, edit a new file named `/etc/logrotate.d/app-logs` and add the following content:  

```
/var/log/app/output.log {
    daily
    rotate 7
    size 50M
    compress
    delaycompress
    missingok
    notifempty
    copytruncate
    create 0644 appuser applogs
}

```

<details>
  <summary>Can you guess what the items in this configuration file do?</summary>
  <ul>
    <li>
      <code>/var/log/app/output.log</code><br />
      Defines the absolute path to the target application log file managed by this policy.<br />
      All configuration parameters inside the enclosing brackets apply directly to this log stream.
    </li>
    <li>
      <code>daily</code><br />
      Specifies the rotation interval.<br />
      The <code>logrotate</code> daemon evaluates the target file on a daily schedule (typically triggered by the system cron job in <code>/etc/cron.daily/</code>).
    </li>
    <li>
      <code>rotate 7</code><br />
      Defines the retention limit.<br />
      The system retains seven historical rotated log archives before purging the oldest file.<br />
      In combination with the <code>daily</code> directive, this provides the engineering team with a rolling one-week audit window of diagnostic history without consuming unbounded storage.
    </li>
    <li>
      <code>size 50M</code><br />
      Establishes a forced size threshold.<br />
      Even if the daily time interval has not fully elapsed, <code>logrotate</code> will trigger a rotation immediately if the active log file reaches or exceeds 50 megabytes.<br />
      This protects the host instance from sudden traffic bursts or runaway debug loops that generate gigabytes of telemetry within a few hours.
    </li>
    <li>
      <code>compress</code><br />
      Compresses older rotated log files using <code>gzip</code> (appending the <code>.gz</code> extension).<br />
      Text-based JSON log structures typically achieve compression ratios of 70% to 90%, freeing up significant disk capacity across host storage pools.
    </li>
    <li>
      <code>delaycompress</code><br />
      Instructs <code>logrotate</code> to postpone the compression of the most recently rotated log file (<code>output.log.1</code>) until the next rotation cycle.<br />
      This directive is essential for maintaining pipeline stability: it guarantees that log collection forwarders such as Fluent Bit have sufficient time to finish reading and tailing remaining records from the previous file without encountering file-locking issues or compressed binary data.
    </li>
    <li>
      <code>missingok</code><br />
      Prevents <code>logrotate</code> from throwing an error or halting the scheduled maintenance run if the target file <code>/var/log/app/output.log</code> does not exist (e.g. if the application has been stopped or has not yet emitted its first event).
    </li>
    <li>
      <code>notifempty</code><br />
      Prevents unnecessary rotation runs if the active log file contains zero bytes.<br />
      This stops the creation of empty, useless <code>.gz</code> archive files during periods of low activity or system maintenance windows.
    </li>
    <li>
      <code>copytruncate</code><br />
      Truncates the active log file in place after making an archival copy, rather than moving the file and creating a brand-new one.<br />
      Standard Linux applications hold open file descriptors to their log paths; if a file is renamed or moved while an application is running, the application process will continue writing to the moved file descriptor until restarted.<br />
      By copying the contents and then truncating the existing file down to zero bytes, <code>copytruncate</code> allows background services (such as Python daemons) to continue logging continuously without requiring a service reload or application downtime.
    </li>
    <li>
      <code>create 0644 appuser applogs</code><br />
      Defines the access permissions and ownership applied to the active log file immediately following rotation.<br />
      Setting file mode <code>0644</code> (read and write for the owner, read-only for group and others) with ownership assigned to <code>appuser:applogs</code> enforces the principle of least privilege.<br />
      Because the unprivileged <code>fluentbit</code> daemon user belongs to the <code>applogs</code> system group, it retains continuous read access across every rotation cycle, preventing recurring <code>EACCES</code> permission denied errors.
    </li>
  </ul>
</details>

Now test the config to ensure it is valid with `sudo logrotate -d /etc/logrotate.d/app-logs` (this runs a "debug" or dry-run).  
It should output similar to:  

```
reading config file /etc/logrotate.d/app-logs
note: 'size' overrides previously specified 'daily'
Reading state from file: /var/lib/logrotate/status
Allocating hash table for state file, size 64 entries
Creating new state
...
...

Handling 1 logs

rotating pattern: /var/log/app/output.log  52428800 bytes (7 rotations)
empty log files are not rotated, old logs are removed
considering log /var/log/app/output.log
Creating new state
  Now: 2026-10-19 13:29
  Last rotated at 2026-10-19 13:00
  log does not need rotating (log size is below the 'size' threshold)
```

This confirms the configuration is valid, but that it does not need to do anything at this time.  
Now let's force it to run to see what it does!  
Re-edit `/etc/logrotate.d/app-logs` and change `size 50M` to `size 100K`, save, and re-run the debug with `sudo logrotate -d /etc/logrotate.d/app-logs`.  
This time, your output should end with something similar to:  

```
rotating pattern: /var/log/app/output.log  102400 bytes (7 rotations)
empty log files are not rotated, old logs are removed
considering log /var/log/app/output.log
Creating new state
  Now: 2026-10-19 13:34
  Last rotated at 2026-10-19 13:00
  log needs rotating
rotating log /var/log/app/output.log, log->rotateCount is 7
dateext suffix '-20261019'
glob pattern '-[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
previous log /var/log/app/output.log.1 does not exist
renaming /var/log/app/output.log.7.gz to /var/log/app/output.log.8.gz (rotatecount 7, logstart 1, i 7), 
renaming /var/log/app/output.log.6.gz to /var/log/app/output.log.7.gz (rotatecount 7, logstart 1, i 6), 
renaming /var/log/app/output.log.5.gz to /var/log/app/output.log.6.gz (rotatecount 7, logstart 1, i 5), 
renaming /var/log/app/output.log.4.gz to /var/log/app/output.log.5.gz (rotatecount 7, logstart 1, i 4), 
renaming /var/log/app/output.log.3.gz to /var/log/app/output.log.4.gz (rotatecount 7, logstart 1, i 3), 
renaming /var/log/app/output.log.2.gz to /var/log/app/output.log.3.gz (rotatecount 7, logstart 1, i 2), 
renaming /var/log/app/output.log.1.gz to /var/log/app/output.log.2.gz (rotatecount 7, logstart 1, i 1), 
log /var/log/app/output.log.8.gz doesn't exist -- won't try to dispose of it
copying /var/log/app/output.log to /var/log/app/output.log.1
truncating /var/log/app/output.log
```

This tells us the extct logic log roration would follow:  

* create the missing `output.log.1`
* increment the various compressed files `*.gz` by 1 (i.e. `2.gz.` to `3.gz`)
* remove the 8th file (`8.gz`) to persist a maximum for 7 days worth of log files

This time, actually run the rotation: `sudo logrotate /etc/logrotate.d/app-logs`.  
Now inspect the app logs directory with `ls -hl /var/log/app`.  
This appear similar to:  

```
-rw-r--r-- 1 appuser applogs 3.0K Oct 19 13:35 output.log
-rw-r--r-- 1 appuser applogs 695K Oct 19 13:35 output.log.1
```

As the original file exceeded the size threshold (`100K`), it has been rotated in `output.log.1` and a new, empty `output.log` now exists.  
Operationally, this keeps disk space used to a minimum as it:  

1. compresses all but the most recent rotated log files, reducing their size
1. removes all but the last 7 days of log files, ensuring these don't take up space indefinitely

One final note... In a production system, this is exactly why logs are shipped to external services via tools such as Fluent Bit.  
Not only does this result in all log files being queryable in a central system, but it allows for greater log retention that is available on local machines.  
This protects both auditing capabilities and individual server/process performance!
