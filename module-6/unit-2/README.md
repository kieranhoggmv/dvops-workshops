# Workshop 2

## Scenario

A junior engineer recently attempted to deploy a Python-based background worker container, but it is failing to process data as the container currently fails to start correctly.  

Your goal in this workshop is to diagnose this issue (and others that occur) using Docker troubleshooting commands and then redeploy the container correctly.  

This exercise will reinforce why relying on immutable architecture makes managing complex environments significantly easier.  

## Prep: Familiarise yourself

Your task consists of the following provided files:  

* `build-deploy.sh`: A build and deployment script (this will be the only file you need to change).
* `Dockerifle`: The build file for the docker image container the task application.
* `settings.json`: A mock config file fo the task application.
* `worker.py`: The Python Worker application for the task.

Have a quick scan through these to gain an understanding of what they do.  
The end goal is that the Python Worker will deploy and run, outputting log entries to show it's starting state.  
**N.B.** The Worker has a _15 second_ delay built in before it fully starts (which shows in the log), to allow you time to prepare any monitoring commands as per the steps you will now perform.



## Task 1: Deploy the container

First, inspect the provided build/deploy script `build-deploy.sh`.  
What do you expect to happen? Let's find out!
Run it with `bash ./build-deploy.sh`.  

You should observe that a new Docker image named `m6u2:latest` is built.  
Check this by running `docker images`.  

You should also have spotted that the script reports the container to be successfully deployed.   



## Task 2: Check the deployment

Our script states that the container is deployed, so why is there apparently a problem?  
Run `docker ps` to see the running container.  
But wait, there's nothing there!  This suggests a problem does indeed exist...  

To find out what's happened, first run `docker ps -a`.  
The `-a` flag outputs _all_ container processes, even those that have failed.  
This commmand will print an output similar to this:
```sh
CONTAINER ID   IMAGE         COMMAND              CREATED          STATUS                              PORTS     NAMES
ed7408b46056   m6u2:latest   "python worker.py"   16 seconds ago   Exited (1) Less than a second ago             m6u2
```
_Reminder: `docker ps -a` lists all deployed containers, including those that have **failed** but are yet to be removed (via the `-a` flag)_  

What has happened here is the container has successfully deployed as per the script, but has exited due to a runtime failure.  
To debug this, let's first inspect the logs with `docker logs m6u2`.  
Your output should appear similar to:
```sh
Starting in 15s...
Starting in 10s...
Starting in 5s...
Starting worker...

Loading configuration...
Unable to load: FileNotFoundError (/app/config/settings.json)
```
This output clearly demonstrates the issue - we're missing a key configuration file!



## Task 3: Add the configuration file

The configuration file is provided as `settings.json`, so simply needs to be added to the container at runtime.  

To do so, edit the `build-deploy.sh` script and add the following flag to the `docker run` command: `-v ${SCRIPT_DIR}/settings.json:/app/config/settings.json`.  
This flag bind mounts a volume to the container at runtime, in this case mounting the `settings.json` file to the `/app/config/settings.json` within the container.  

Now re-run the `build-deploy` script to see it take effect.

But wait! There's a new failure:  
```sh
docker: Error response from daemon: Conflict. The container name "/m6u2" is already in use by container "da8b4e37419d6e9c972a737c94f2be5a1b3f254de3cc8d2778a4baecc5173805". You have to remove (or rename) that container to be able to reuse that name.
```
This error simply means we still have the deployed container registered and cannot redeploy this.  
Therefore you also need to update the `build-deploy.sh` script to clean up any existing containers with the matching `m6u2` name.  
Add this to your script where you think it is appropriate:  
```sh
docker stop m6u2 > /dev/null 2>&1
docker rm m6u2 > /dev/null 2>&1
```
_N.B. The `stop` command stops any running container of the same name, whereas `rm` removes it completely once stopped._

Now re-run the script and you should no longer encounter the conflict error.

Now we can check the `settings.json` file is mounted correctly.  
Run `docker inspect m6u2` to print the active configuration for the container and look for the `Mounts` section, which should appear similar to:  
```json
"Mounts": [
    {
        "Type": "bind",
        "Source": "settings.json",
        "Destination": "/app/config/settings.json",
        "Mode": "",
        "RW": true,
        "Propagation": "rprivate"
    }
],
```
If your config file has mounted correctly, you should see a mount entry similar to the above (your `Source` path is likely different!).  

Once the container has launched, use `docker logs -f m6u2` to observe the output (`-f` follows the log, rather than printing and exiting).



## Task 4: OOMKilled...

You might have noticed your previous log output stopped printing and appears similar to:  
```sh
Starting in 15s...
Starting in 10s...
Starting in 5s...
Starting worker...

Loading configuration...
Success: {'processing_mode': 'batch', 'threads': 4}

Allocating memory for dataset (requires ~100MB)...
Allocating memory chunk 1 (~5MB)...
Allocating memory chunk 2 (~10MB)...
Allocating memory chunk 3 (~15MB)...
Allocating memory chunk 4 (~20MB)...
Allocating memory chunk 5 (~25MB)...
Allocating memory chunk 6 (~30MB)...
Allocating memory chunk 7 (~35MB)...
Allocating memory chunk 8 (~40MB)...
Allocating memory chunk 9 (~45MB)...
Allocating memory chunk 10 (~50MB)...
```

The good news here is you can see that the configuration file has now been successfully read.  
But why did the log stop printing?  

Check `docker ps -a` once again and you will see it again has `Exited` but this time with the code `137`.  
This means that it has exited with an `OOMKilled` error - it has run out of memory.  

You can verify this by inspecting the current container state: `docker inspect m6u2`.  
Look for the `State` section, which will appear similar to:  
```json
"State": {
    "Status": "exited",
    "Running": false,
    "Paused": false,
    "Restarting": false,
    "OOMKilled": true,
    "Dead": false,
    "Pid": 0,
    "ExitCode": 137,
    "Error": "",
},
```
The key property you're looking for is `OOMKilled` which shows as `true`.  

From the log output and the deploy script, can you determine why this has occurred?



## Task 5: Fixing OOMKilled

There are two items you should be able to identify:  

Firstly, in the log output there is the following line: `Allocating memory for dataset (requires ~100MB)...`.  
Note the statement that this **requires ~100MB**.

Secondly, in the `build-deploy.sh` script, the `docker run` command has the following:  
```sh
  -m 64m \
  --memory-swap 64m \
```
This limits the memory available to the container to just `64MB`!  
This then is the source of the problem.  
Let's fix it by increasing the container memory allowance to `128MB`.  
Re-run the script...  

As soon as the container is deployed, follow the logs again with `docker logs -f m6u2`.  

This time, your output should look similar to:
```sh
Starting in 15s...
Starting in 10s...
Starting in 5s...
Starting worker...

Loading configuration...
Success: {'processing_mode': 'batch', 'threads': 4}

Allocating memory for dataset (requires ~100MB)...
Allocating memory chunk 1 (~5MB)...
Allocating memory chunk 2 (~10MB)...
Allocating memory chunk 3 (~15MB)...
Allocating memory chunk 4 (~20MB)...
Allocating memory chunk 5 (~25MB)...
Allocating memory chunk 6 (~30MB)...
Allocating memory chunk 7 (~35MB)...
Allocating memory chunk 8 (~40MB)...
Allocating memory chunk 9 (~45MB)...
Allocating memory chunk 10 (~50MB)...
Allocating memory chunk 11 (~55MB)...
Allocating memory chunk 12 (~60MB)...
Allocating memory chunk 13 (~65MB)...
Allocating memory chunk 14 (~70MB)...
Allocating memory chunk 15 (~75MB)...
Allocating memory chunk 16 (~80MB)...
Allocating memory chunk 17 (~85MB)...
Allocating memory chunk 18 (~90MB)...
Allocating memory chunk 19 (~95MB)...
Allocating memory chunk 20 (~100MB)...
Memory allocation complete

Entering normal operation...
Active and awaiting commands...
Active and awaiting commands...
```
**Success!** The application is now running correctly!



## Task 6: Checking resource allocation

Even though the application is now deployed, there is one final check worth performing.  
Run `docker stats m6u2` to view the resources usage statistics, which should appear similar to:  
```sh
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT   MEM %     NET I/O         BLOCK I/O    PIDS
db10a8e13769   m6u2      0.00%     113.8MiB / 128MiB   88.93%    3.97kB / 126B   0B / 479kB   1
```
From this output, the primary item is `MEM USAGE / LIMIT`.  
You should see yours is similar to the above, where the usage is just over `100MB` (this is the script-reserved amount plus general container overhead) and the limit is the `128MiB` you configured earlier.  

Congratulations! You have successfully repaired the deployment using immutable infrastructure principles.