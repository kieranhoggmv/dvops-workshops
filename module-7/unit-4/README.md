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

# Workshop 4

___

### Access and Credentials

| Item | Detail |
| :--- | :--- |
| User |+++@lab.VirtualMachine({VIRTUAL_MACHINE_NAME}).Username+++| 
| Password |+++@lab.VirtualMachine({VIRTUAL_MACHINE_NAME}).Password+++| 

___

## Scenario

You are acting as the primary DevOps engineer on-call for Apex Settlement Systems.  
At 02:15, alerting systems triggered a critical page: the core payment clearing API is returning HTTP 500 errors to all users.  

In this session, you will triage the outage, isolate the corrupted infrastructure, execute a guarded disaster recovery pipeline, and steer network traffic to a recovery node.  
Finally, you will conduct a blameless post-mortem using system logs to reconstruct the timeline and generate automated guardrails.


===

## Prep: Familiarisation

The VM has a number of helper commands you can run:  

* `start-env`: creates and starts the mock environment via Docker
* `restart-env`: restarts the mock environment via Docker (if created)
* `delete-env`: completely destroys and resets the mock environment
* `restore-db`: restores previous database snapshots to the database
* `smoke-test`: a set of smoke tests that ensure the running environment is valild

The mock environment files can all be found at `/opt/m7u4`.  
Take a moment to have a look through its contents.  

The mock environment consists of the following services:  

* `m7u4-nginx-proxy`: an nginx proxy that routes traffic to the backend application
* `m7u4-app-primary`: the primary application instance, running on port 5000
* `m7u4-app-recovery`: the secondary (DR) application instance, running on port 5001
* `m7u4-postgres-db`:  the database backing the application

Now start the environment with `start-env`.  
This should result in:  

``` 
[+] up 6/6
 ✔ Network m7u4_m7u4-network   Created
 ✔ Volume m7u4_pgdata          Created
 ✔ Container m7u4-postgres-db  Healthy
 ✔ Container m7u4-app-recovery Healthy
 ✔ Container m7u4-app-primary  Healthy
 ✔ Container m7u4-nginx-proxy  Healthy
```

Next, execute the `smoke-test` command, which will output similar to:  

```
=== Commencing Post-Recovery Disaster Recovery Validation Suite ===

[2026-10-21T10:04:49Z] [INITIATED] Post-recovery validation testing suite started.

Checking Web Service HTTP response... FAILED (HTTP 500)
[2026-10-21T10:04:49Z] [HTTP_PROBE_FAILED] Health probe failed with HTTP status code: 500

Validation Error: Application failed HTTP health check on http://localhost:8080/healthz
```

Not good, this proves to you that the running environment is broken!

====

## Task 1: Incident Triage

In this task you will diagnose the sudden outage of the core application by inspecting the web ingress endpoint and evaluating container logs to identify the root cause without jumping to premature conclusions.  

The first check is to verify the application is running.  
Run `docker ps --filter "name=m7u4-app-primary"` and you should see something similar to:

```
CONTAINER ID   IMAGE             COMMAND           CREATED          STATUS          PORTS                                                   NAMES
ed84e8d7bc30   m7u4-app:latest   "python app.py"   28 seconds ago   Up 22 seconds   0.0.0.0:5000->5000/tcp, [::]:5000->5000/tcp, 5001/tcp   m7u4-app-primary
```

This tells you the application is up and running correctly.  

The next step then is to check the application endpoint with `curl -i http://localhost:8080`.  
This will appear as follows:

```
HTTP/1.1 500 INTERNAL SERVER ERROR
Server: nginx/1.31.7
Date: Wed, 21 Oct 2026 10:18:04 GMT
Content-Type: application/json
Content-Length: 247
Connection: keep-alive
Cache-Control: no-store, no-cache, must-revalidate, max-age=0
Pragma: no-cache

{"details":"connection to server at \"postgres-db\" (172.18.0.2), port 5432 failed: FATAL:  database \"appdb\" does not exist\n","error":"Database connectivity failed","node_role":"primary","service":"payment-clearing-engine","status":"degraded"}
```

This response indicates that the nginx proxy has connected to the downstream application but has received a HTTP 500 error as the app isn't running correctly.  
The log output from the application shows a `degraded` status due to a missing `appdb` database.  

To more clearly read this output, let's run it through `jq` with `curl -s http://localhost:8080 | jq`:  

```json
{
  "details": "connection to server at \"postgres-db\" (172.18.0.2), port 5432 failed: FATAL:  database \"appdb\" does not exist\n",
  "error": "Database connectivity failed",
  "node_role": "primary",
  "service": "payment-clearing-engine",
  "status": "degraded"
}
```

Finally, let's check the application log for any other potential issues with `docker logs m7u4-app-primary --tail 20`.  
This will appear similar to:  

```
2026-10-21 10:17:13,451 [INFO] [settlement-api] Starting settlement service on port 5000 with role [primary]
 * Serving Flask app 'app'
 * Debug mode: off
2026-10-21 10:17:13,564 [INFO] [werkzeug] WARNING: This is a development server. Do not use it in a production deployment. Use a production WSGI server instead.
 * Running on all addresses (0.0.0.0)
 * Running on http://127.0.0.1:5000
 * Running on http://172.18.0.3:5000
2026-10-21 10:17:13,565 [INFO] [werkzeug] Press CTRL+C to quit
2026-10-21 10:18:04,981 [ERROR] [settlement-api] Ingress route database failure on node [primary]: connection to server at "postgres-db" (172.18.0.2), port 5432 failed: FATAL:  database "appdb" does not exist

2026-10-21 10:18:04,982 [INFO] [werkzeug] 172.18.0.5 - - [21/Oct/2026 10:18:04] "GET / HTTP/1.1" 500 -
2026-10-21 10:18:27,602 [ERROR] [settlement-api] Ingress route database failure on node [primary]: connection to server at "postgres-db" (172.18.0.2), port 5432 failed: FATAL:  database "appdb" does not exist

2026-10-21 10:18:27,602 [INFO] [werkzeug] 172.18.0.5 - - [21/Oct/2026 10:18:27] "GET / HTTP/1.1" 500 -
```

From both the previous `curl` check and the application logs, it's clear that the application is unable to connect to its expected database `appdb` as this doesn't exist!

===

## Task 2: Node Fencing and Isolation

Having identified a database problem, before that is fixed, in this task you will forcefully isolate the failing primary container from the network to prevent split-brain data corruption during the database restoration phase.  
Note: in this VM, the recovery node is already in place. In a production setup, you would likely need to also provision this using IaC or similar.  

First, forcefully halt the active primary application to stop it from processing any lingering in-flight requests with `docker stop --timeout 5 m7u4-app-primary`.  
Verify the application is no longer running with `docker ps --filter "name=m7u4-app-primary"` (there should be no running container).  

Next, ensure complete isolation by detaching the container from the Docker bridge network that acts as the environment network.  
To do this, run `docker network disconnect --force m7u4-network m7u4-app-primary`.  
If successful, this should return no response, however we can check the container isn't registered on the network by running `docker network inspect m7u4-network | jq '.[0].Containers'`:  

```json
{
  "59d7b50668de2982123dd5ab32cfb9cbb648cf80db53921b8b8c2d2d99e6f3d2": {
    "Name": "m7u4-nginx-proxy",
    "EndpointID": "82f66a1d475b9b86f870ada8976d0e48655cdbd4bc071426169a3713940a8920",
    "MacAddress": "8e:51:fa:26:f1:ff",
    "IPv4Address": "172.18.0.5/16",
    "IPv6Address": ""
  },
  "e5bd7385965b74834aeb2e4b2507ae11e3a991a52e030ee6f69ca1df4f027c54": {
    "Name": "m7u4-app-recovery",
    "EndpointID": "beb7fade95d176f7ddd29c276bc90e41df64a14a2a71dfa15cd299abde2a7cc2",
    "MacAddress": "c6:e8:86:92:26:98",
    "IPv4Address": "172.18.0.4/16",
    "IPv6Address": ""
  },
  "ee2b5f0bda3a84f28764c4380156624873ee03e41be7ded87f41a2a056a2bd83": {
    "Name": "m7u4-postgres-db",
    "EndpointID": "a13415e68901098dbe2062dbf0e325645d938a24e4d9364fd5346bfc1d352133",
    "MacAddress": "02:7f:a3:70:57:9f",
    "IPv4Address": "172.18.0.2/16",
    "IPv6Address": ""
  }
}
```

As you can see, the `m7u4-app-primary` container is not registered on the network at all.  
This means that even if the container restarts accidentally, it will have no network path to the database, and remains isolated.  

Now check the public endpoint to ensure that this is no longer accessible with: `curl -i http://localhost:8080`.  
After a few seconds, you should see the following HTTP 504:  

```
HTTP/1.1 504 Gateway Time-out
Server: nginx/1.31.7
Date: Wed, 21 Oct 2026 10:20:15 GMT
Content-Type: text/html
Content-Length: 167
Connection: keep-alive
Cache-Control: no-store, no-cache, must-revalidate, max-age=0
Pragma: no-cache

<html>
<head><title>504 Gateway Time-out</title></head>
<body>
<center><h1>504 Gateway Time-out</h1></center>
<hr><center>nginx/1.31.7</center>
</body>
</html>
```

This output shows that we have successfully connected to the nginx proxy, however as the downstream app is now unavailable, it returns a `504 Gateway Timeout` instead.  
You can also further verify this by attempting to connect directly to the application with `curl -i http://localhost:5000/healthz`.  
This will return `curl: (7) Failed to connect to localhost port 5000 after 0 ms: Couldn't connect to server` as the application is not running.

===

## Task 3: Snapshot Verification and Database Restoration

Now you'll safely restore the application database from an immutable backup snapshot, ensuring safety guardrails prevent accidental execution against non-recovery environments.  

The latest database snapshot can be found at `/opt/m7u4/backups/db-snapshot-latest.sql`.  

Before applying this, we first need to validate the file checksum against that recorded in the snapshot manifest, ensuring the snapshot is valid.  
To do so, run:  

```
sha256sum /opt/m7u4/backups/db-snapshot-latest.sql
cat /opt/m7u4/backups/db-snapshot-manifest.json | jq -r '.integrity.sha256_checksum'
```

This should output:  

```
8b315a64fc273b664b3365ad444bd24085cdea3a861583109067cb939b671892  /opt/m7u4/backups/db-snapshot-latest.sql
8b315a64fc273b664b3365ad444bd24085cdea3a861583109067cb939b671892
```

As these both match, you can be assured that the snapshot is valid as per the manifest and has not been tampered with!  
(Note: if you review `/opt/m7u4/bin/restore-db`, you will see this check is included.)

The next step is to restore that snapshot.  
To do so, run `restore-db --snapshot /opt/m7u4/backups/db-snapshot-latest.sql`:  

```
[2026-10-21T10:20:48Z] [INITIATED] Restoration started against container: m7u4-postgres-db
[2026-10-21T10:20:48Z] [ABORTED] Safety guardrail prevented execution: TARGET_ENVIRONMENT not set to 'disaster-recovery'.
Error: TARGET_ENVIRONMENT must be set to 'disaster-recovery'.
```

In this output, you can see that the script has halted immediately, and performed no action, with the error `Error: TARGET_ENVIRONMENT must be set to 'disaster-recovery'.`.  
This is an intentional guard added to the `restore-db` script to ensure you're targeting the correct environment, as you should in any production script!  
In order to run the script correctly, add the missing variable: `TARGET_ENVIRONMENT="disaster-recovery" restore-db --snapshot /opt/m7u4/backups/db-snapshot-latest.sql`.  
This should now run correctly and output similar to:  

```
[2026-10-21T10:21:08Z] [INITIATED] Restoration started against container: m7u4-postgres-db
[2026-10-21T10:21:08Z] [CHECKSUM_VERIFIED] Cryptographic SHA-256 signature verified.
[2026-10-21T10:21:08Z] [DB_RECREATING] Recreating database appdb inside container.
NOTICE:  database "appdb" does not exist, skipping
[2026-10-21T10:21:08Z] [IMPORTING_DATA] Streaming SQL snapshot into container database.
[2026-10-21T10:21:09Z] [COMPLETED] Database successfully restored inside container.
Container database restoration completed successfully.
```

You can see from this output that the:  

* checksum verification step you performed earlier has been executed
* missing `appdb` database is created
* snapshot loaded into the database successfully

===

# Task 4: Traffic Steering and Reverse Proxy Failover

Now that the database has been restored, it's time to promote the isolated recovery backend container and update the nginx reverse proxy configuration to seamlessly redirect incoming traffic from the failed primary port to the recovery port.  

To begin, ensure that the recovery application is running correctly with `docker ps --filter "name=m7u4-app-recovery"`.  
Your output should be similar to:  

```
CONTAINER ID   IMAGE             COMMAND           CREATED         STATUS         PORTS                                                   NAMES
e5bd7385965b   m7u4-app:latest   "python app.py"   4 minutes ago   Up 4 minutes   5000/tcp, 0.0.0.0:5001->5001/tcp, [::]:5001->5001/tcp   m7u4-app-recovery
```

Now verify that the application is healthy by running `curl -i http://localhost:5001/healthz`, which should return:  

```
HTTP/1.1 200 OK
Server: Werkzeug/3.1.9 Python/3.15.0
Date: Wed, 21 Oct 2026 10:21:41 GMT
Content-Type: application/json
Content-Length: 105
Connection: close

{"database":"connected","node_role":"recovery","port":5001,"records_available":12450,"status":"healthy"}
```

This output demonstrates that the application is running _and_ healthy, as can be seen from the `status` in the JSON output.  

As you now know the application itself is healthy (meaning the database connection is also correct), it's time to set this live.  
To do so, you need to edit the nginx configuration and reload this.  
Edit `/opt/m7u4/nginx/default.conf` and change the `upstream application_backend` block at the beginning of the file to the following:  

```
upstream application_backend {
    server m7u4-app-recovery:5001 max_fails=2 fail_timeout=5s;
}
```

Now check the configuration is valid with `docker exec m7u4-nginx-proxy nginx -t`, which should return:  

```
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

Finally, reload nginx to pick up the config changes and bring your application back to life using the recovery node!  
Run `docker exec m7u4-nginx-proxy nginx -s reload` which should output similar to:  

```
2026/10/21 10:22:58 [notice] 29#29: signal process started
```

Check you can get a successful response from the public endpoint using `curl -i http://localhost:8080`:  

```
HTTP/1.1 200 OK
Server: nginx/1.31.7
Date: Wed, 21 Oct 2026 10:23:12 GMT
Content-Type: application/json
Content-Length: 136
Connection: keep-alive
Cache-Control: no-store, no-cache, must-revalidate, max-age=0
Pragma: no-cache

{"listening_port":5001,"node_role":"recovery","service":"payment-clearing-engine","status":"operational","verified_transactions":12450}
```

Success! Once again, pipe the output through `jq`: `curl -s http://localhost:8080 | jq`.  
The output should appear as:  

```json
{
  "listening_port": 5001,
  "node_role": "recovery",
  "service": "payment-clearing-engine",
  "status": "operational",
  "verified_transactions": 12450
}
```

This shows all is working correctly, and that the recovery application is serving requests as can be seen by `listening_port` and `node_role`.

===

## Task 5: Automating Post-Recovery Validation

As the application and database are now recovered, it's time to run the automated smoke test suite to validate HTTP availability, verify relational database record counts, and dispatch synthetic end-to-end write transactions.  

To do so, you will run the pre-built `smoke-test` which can be found in `/opt/m7u4/bin`.  

<details>
  <summary>Before executing the tests, can you tell what checks are being performed?</summary>
  <ol>
    <li><strong>HTTP Probe:</strong> Verifies the public endpoint (<code>localhost:8080/healthz</code>) returns HTTP 200.</li>
    <li><strong>Data Parity:</strong> Queries PostgreSQL to ensure the transaction row count matches the original backup manifest perfectly.</li>
    <li><strong>Schema Integrity:</strong> Audits foreign keys to ensure no orphaned relational records exist.</li>
    <li><strong>Synthetic Write Test:</strong> Submits a test JSON payload through the Nginx proxy to prove the database is not stuck in read-only mode.</li>
  </ol>
</details>

Go ahead and run `smoke-test`, your output will appear similar to:

```
=== Commencing Post-Recovery Disaster Recovery Validation Suite ===
[2026-10-21T10:29:23Z] [INITIATED] Post-recovery validation testing suite started.

Checking Web Service HTTP response... OK (HTTP 200)
[2026-10-21T10:29:23Z] [HTTP_PROBE_SUCCESS] Web reverse proxy and recovery backend responded with HTTP 200 OK.

Verifying record count parity against snapshot manifest... OK (12450 records verified)
[2026-10-21T10:29:23Z] [DATA_PARITY_SUCCESS] Transaction records match manifest count exactly: 12450

Auditing relational integrity (orphaned foreign key audit)... OK (Zero orphan records detected)
[2026-10-21T10:29:23Z] [SCHEMA_INTEGRITY_SUCCESS] Foreign key constraints validated with 0 orphaned records.

Dispatching synthetic write transaction through proxy... OK (Write acknowledged)
[2026-10-21T10:29:24Z] [SYNTHETIC_TEST_SUCCESS] Synthetic transaction verified end-to-end database write and read capabilities.

[2026-10-21T10:29:24Z] [PASSED] All disaster recovery smoke tests and integrity gates passed successfully.

=== All validation gates passed: Ready for live production traffic cutover ===
```

As a finaly check, run `curl -s http://localhost:8080 | jq -r '.status'` which should return `operational`.

===

## Task 6: Timeline Reconstruction and Blameless Incident Review

Throughout the workshop, some of the scripts you have been running have been populating the `/var/log/m7u4-incident-timeline.log` logfile.  
This is created so that you can reconstruct the timeline of events undertaken as part of disaster recovery.  
Now it's time to inspect this structured incident timeline log to calculate RTO performance and conduct a blameless post-mortem review that converts operational failures into automated engineering guardrails.  

Note that this is only a basic example and doesn't incorporate logs from many of the manual checks you've performed.  
In a fully productionised setup, you would aim to script most of what you've performed manually here, in order to construct a more thorough logfile!

Run `cat /var/log/m7u4-incident-timeline.log | jq -r '[.timestamp, .stage, .status, .message] | @tsv' | column -t -s $'\t'` to generate a timeline from your log file.  
This will output similar to:  

```

2026-10-21T10:20:48Z  RESTORE_DB  INITIATED                 Restoration started against container: m7u4-postgres-db
2026-10-21T10:20:48Z  RESTORE_DB  ABORTED                   Safety guardrail prevented execution: TARGET_ENVIRONMENT not set to 'disaster-recovery'.
2026-10-21T10:21:08Z  RESTORE_DB  INITIATED                 Restoration started against container: m7u4-postgres-db
2026-10-21T10:21:08Z  RESTORE_DB  CHECKSUM_VERIFIED         Cryptographic SHA-256 signature verified.
2026-10-21T10:21:08Z  RESTORE_DB  DB_RECREATING             Recreating database appdb inside container.
2026-10-21T10:21:08Z  RESTORE_DB  IMPORTING_DATA            Streaming SQL snapshot into container database.
2026-10-21T10:21:09Z  RESTORE_DB  COMPLETED                 Database successfully restored inside container.
2026-10-21T10:28:11Z  SMOKE_TEST  INITIATED                 Post-recovery validation testing suite started.
2026-10-21T10:28:12Z  SMOKE_TEST  HTTP_PROBE_SUCCESS        Web reverse proxy and backend responded with HTTP 200 OK.
2026-10-21T10:28:23Z  SMOKE_TEST  INITIATED                 Post-recovery validation testing suite started.
2026-10-21T10:28:23Z  SMOKE_TEST  HTTP_PROBE_SUCCESS        Web reverse proxy and backend responded with HTTP 200 OK.
2026-10-21T10:28:29Z  SMOKE_TEST  INITIATED                 Post-recovery validation testing suite started.
2026-10-21T10:28:29Z  SMOKE_TEST  HTTP_PROBE_SUCCESS        Web reverse proxy and backend responded with HTTP 200 OK.
2026-10-21T10:29:23Z  SMOKE_TEST  INITIATED                 Post-recovery validation testing suite started.
2026-10-21T10:29:23Z  SMOKE_TEST  HTTP_PROBE_SUCCESS        Web reverse proxy and recovery backend responded with HTTP 200 OK.
2026-10-21T10:29:23Z  SMOKE_TEST  DATA_PARITY_SUCCESS       Transaction records match manifest count exactly: 12450
2026-10-21T10:29:23Z  SMOKE_TEST  SCHEMA_INTEGRITY_SUCCESS  Foreign key constraints validated with 0 orphaned records.
2026-10-21T10:29:24Z  SMOKE_TEST  SYNTHETIC_TEST_SUCCESS    Synthetic transaction verified end-to-end database write and read capabilities.
2026-10-21T10:29:24Z  SMOKE_TEST  PASSED                    All disaster recovery smoke tests and integrity gates passed successfully.
```

Now calculate your recovery metrics.  
Identify the timestamp recovery began, and when the smoke test suite passed (in the output above, that would be `2026-10-21T10:20:48Z` and `2026-10-21T10:29:24Z`).  
Did your execution meet the 30 minute RTO?  

Next, conduct a blameless "5 Whys" analysis to be discussed in your debrief.  
Assume the primary database corruption was triggered by an engineer running a bad script because their terminal windows looked identical.  
**Do not write "human error" as the root cause.**
Here are some example questions you could ask:  

1. Why did the database crash?
1. Why was it run on production?

Finally, draft some actionable guardrails that would help encompass "You Build It, You Run It".  
Based on the timeline and the 5 Whys, define at least two backlog tickets to prevent this in the future, to be discussed in your debrief.
