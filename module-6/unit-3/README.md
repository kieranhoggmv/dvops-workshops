# Workshop 3

Welcome to the Unit 3 Skills Application workshop.  
As DevOps engineer, your primary responsibility is to protect the production environment by ensuring all deployments adhere to immutable architecture principles and strict security baselines.



## Scenario

You are currently logged into an Ubuntu Virtual Machine acting as a production host.  
A developer on your team has deployed a new data-processing container using a basic docker run command.  
Unfortunately, the deployment has major flaws.  

The container is consuming far too much memory (causing the host server to lag), it is running with full root privileges (creating a severe security vulnerability), and it lacks a lifecycle policy, meaning it fails to restart when the application inevitably crashes.  

Your objective in this workshop is to tear down this vulnerable deployment and redeploy it strictly following DevOps best practices.



## Prep: Familiarise yourself

Your task consists of the following provided files:  

* `app.py`: The Python application being run.
* `build-and-deploy.sh`: The application build and deployment script. _(This is the only file you need to edit!)_
* `Dockerfile`: The build file for the docker image container the task application.

Have a quick scan through these to gain an understanding of what each file does.


## Task 1: Deploy the initial application

Ensure the `m6u3` application isn't currently running with `docker ps -a`.  
(If it is, run `docker stop m6u3` and `docker rm m6u3` as required.)  

Now run `bash ./build-and-deploy.sh` to build and deploy in the initial application.  
Run `docker ps` to ensure this is running.


## Task 2: Check execution privileges

Now the application is running, there a number of issues we need to diagnose.  

First, run `docker exec -it m6u3 id -u` to output the current running user ID.  
This will output `0` which denotes the `root` user.  

**Running a container as the `root` user is a critical security anti-pattern.**  
If a malicious actor manages to exploit a vulnerability in this application, running as `root` allows them to potentially break out of the container isolation and compromise your entire host operating system!


## Task 3: Check resource consumption

Next, we need to observe the resources being used by the running application.  
Use `docker stats m6u3` to view how the container is performing.  
What do you notice?  

As the application is mocking data processing, it is continually using an additional ~20MB of memory every 2 seconds.  
In the `stats` output you can observe that the `MEM USAGE` value continually increases and is getting pretty large!  

Furthermore, the `LIMIT` value reflects the entire memory available on the host OS when the container started.  
Combined, this means that the container is being allowed to use up to the maximum memory of the host OS (not good!) and will continue to run until it fills this.  
Can you see why this might not be a good thing?  
You might even have noticed the performance of your VM is slowing down because of this!  

For now, let's stop the container before we hit any issues!  
Run `docker stop m6u3` to do just this.

Lastly, run `docker logs m6u3` to observe the output.  
You can see from the log that the running user ID is `0` and also that it is continually consuming additionally memory as long as it runs.  

---

As an addition, you can run combined docker output (when running) to see the status of the application: `docker ps; docker stats --no-stream; docker logs --tail 10 m6u3`.  
This command will output the current running state of the container, the immediate `stats` and the last 10 lines of the log output, all from one cli request.  
This single line chains three distinct Docker commands together using semicolons (;) to execute them sequentially:  
* `docker ps`: Lists all currently running containers.
* `docker stats --no-stream`: Grabs a single, immediate snapshot of resource utilisation (CPU and memory consumption) without locking up your terminal in a continuous live-streaming loop (no-stream).
* `docker logs --tail 10 m6u3`: Pulls only the trailing end of the application logs for `m6u3`, displaying precisely the last 10 lines (`--tail 10`) to check recent processing batches and verify activity without flooding your screen.

Here is an example of what you might have seen running the above commands at different intervals (we will compare this later):  

**After ~10 seconds**  
```sh
CONTAINER ID   IMAGE         COMMAND           CREATED          STATUS          PORTS     NAMES
b018bf8e3b21   m6u3:latest   "python app.py"   10 seconds ago   Up 10 seconds             m6u3
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT    MEM %     NET I/O         BLOCK I/O   PIDS
b018bf8e3b21   m6u3      3.49%     144.3MiB / 3.82GiB   3.69%     2.77kB / 126B   0B / 0B     1
Starting data processor service...
Running as user ID: 0
Beginning batch processing...
Processed batch #1 (approx. memory used: ~20MB)
Processed batch #2 (approx. memory used: ~40MB)
Processed batch #3 (approx. memory used: ~60MB)
Processed batch #4 (approx. memory used: ~80MB)
Processed batch #5 (approx. memory used: ~100MB)
Processed batch #6 (approx. memory used: ~120MB)
Processed batch #7 (approx. memory used: ~140MB)
```

**After ~60 seconds**  
```sh
CONTAINER ID   IMAGE         COMMAND           CREATED          STATUS          PORTS     NAMES
b018bf8e3b21   m6u3:latest   "python app.py"   57 seconds ago   Up 57 seconds             m6u3
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT    MEM %     NET I/O         BLOCK I/O     PIDS
b018bf8e3b21   m6u3      3.47%     605.2MiB / 3.82GiB   15.47%    3.12kB / 126B   0B / 28.7kB   1
Processed batch #20 (approx. memory used: ~400MB)
Processed batch #21 (approx. memory used: ~420MB)
Processed batch #22 (approx. memory used: ~440MB)
Processed batch #23 (approx. memory used: ~460MB)
Processed batch #24 (approx. memory used: ~480MB)
Processed batch #25 (approx. memory used: ~500MB)
Processed batch #26 (approx. memory used: ~520MB)
Processed batch #27 (approx. memory used: ~540MB)
Processed batch #28 (approx. memory used: ~560MB)
Processed batch #29 (approx. memory used: ~580MB)
Processed batch #30 (approx. memory used: ~600MB)
```

As you can see, after just one minute of operation, the application is already beginning to consume significant memory!

## Task 4: Implement resource boundaries (part 1)

Now that we've seen that the application is both able to run as `root` and consume excessive memory, it's time to fix the `build-and-deploy` script to prevent this!

We need to the do the following:  

* Restrict the runtime user to non-`root`
* Restrict the memory usage of the application to non more than 256MB
* Allow the application to auto-restart if it terminates, unless intentionally stopped

Either run `docker run --help` or view https://docs.docker.com/reference/cli/docker/container/run/#options for a list of options available to the command.  
Can you tell which option flags and values you need to apply, and how to test these?  

<details>
  <summary>Show hint...</summary>
  <p>When looking through the command options, focus your search on flags related to memory management, startup/restart behavior, and username/user ID execution.</p>
  <p>Consider what you've just learned about configuring commands:</p>
  <ul>
    <li><strong>Memory:</strong> What flag and value limits RAM usage?</li>
    <li><strong>Restart:</strong> What string option ensures the container self-heals unless manually stopped?</li>
    <li><strong>User Identity:</strong> What flag and numeric value avoid running as the default root user?</li>
  </ul>
</details>


## Task 5: Implement resource boundaries (part 2)

Hopefully you've an idea what needs to happen but here we'll apply the fixes needed.  
Open `build-and-deploy.sh` and amend the `docker run` command to the following:  
```sh
docker run -d \
  --name ${APP_NAME} \
  --memory 256m \
  --memory-swap 256m \
  --restart unless-stopped \
  --user 1000 \
  ${APP_NAME}:latest
```

* `-m` and `--memory-swap 256m` restrict container memory to 256MB
* `--restart unless-stopped` allows the container to restart on failure, unless manually stopped
* `--user 1000` sets the runtime user to `1000` (common practice), a non-`root` user


## Task 6: Verify containment and self-healing

Now that we've updated the script, it's time to run and verify the changes all work!  
Run `bash ./build-and-deploy.sh` to deploy the container with the updated settings.  

First, use `docker ps` to ensure the application is running.  

Next, run `docker exec -it m6u3 id -u` to verify the application is running as user ID `1000`.

---

Run `docker stats --no-stream m6u3` to check our memory limit is in place.  
This should output similar to:  
```sh
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT   MEM %     NET I/O         BLOCK I/O   PIDS
4cba939b5846   m6u3      0.00%     184.5MiB / 256MiB   72.07%    2.84kB / 126B   0B / 0B     1
```

---

Finally, check the logs with `docker logs m6u3`.  
If you've been quick, you may just see something similar to:  
```sh
Starting data processor service...
Running as user ID: 1000
Beginning batch processing...
Processed batch #1 (approx. memory used: ~20MB)
Processed batch #2 (approx. memory used: ~40MB)
Processed batch #3 (approx. memory used: ~60MB)
Processed batch #4 (approx. memory used: ~80MB)
Processed batch #5 (approx. memory used: ~100MB)
Processed batch #6 (approx. memory used: ~120MB)
Processed batch #7 (approx. memory used: ~140MB)
```

But if it's been a couple of minutes, you may see:  
```sh
Starting data processor service...
Running as user ID: 1000
Beginning batch processing...
Processed batch #1 (approx. memory used: ~20MB)
Processed batch #2 (approx. memory used: ~40MB)
Processed batch #3 (approx. memory used: ~60MB)
Processed batch #4 (approx. memory used: ~80MB)
Processed batch #5 (approx. memory used: ~100MB)
Processed batch #6 (approx. memory used: ~120MB)
Processed batch #7 (approx. memory used: ~140MB)
Processed batch #8 (approx. memory used: ~160MB)
Processed batch #9 (approx. memory used: ~180MB)
Processed batch #10 (approx. memory used: ~200MB)
Processed batch #11 (approx. memory used: ~220MB)
Starting data processor service...
Running as user ID: 1000
Beginning batch processing...
Processed batch #1 (approx. memory used: ~20MB)
```

Can you spot the difference?  
Both outputs are expected, but the latter shows where the container has auto-restarted due to hitting the memory limit!    

---

Now run `docker stats m6u3` to continually output the resources used by the container.  
If you leave this for a few minutes, you should observe that the `MEM USAGE` counter continues to increase until it nears the `LIMIT`.  
At this point the container will fail and restart (due to `OOMKilled`), so the `MEM USAGE` will drop as the container restarts.  
This is an example of **self-healing** in action!  

Using the same combined commands as earlier (`docker ps; docker stats --no-stream; docker logs --tail 10 m6u3`) you can further observe this.  
The output will appear similar to:  
```sh
CONTAINER ID   IMAGE         COMMAND           CREATED          STATUS          PORTS     NAMES
4cba939b5846   m6u3:latest   "python app.py"   15 seconds ago   Up 14 seconds             m6u3
CONTAINER ID   NAME      CPU %     MEM USAGE / LIMIT   MEM %     NET I/O         BLOCK I/O   PIDS
4cba939b5846   m6u3      0.00%     184.5MiB / 256MiB   72.07%    2.84kB / 126B   0B / 0B     1
Running as user ID: 1000
Beginning batch processing...
Processed batch #1 (approx. memory used: ~20MB)
Processed batch #2 (approx. memory used: ~40MB)
Processed batch #3 (approx. memory used: ~60MB)
Processed batch #4 (approx. memory used: ~80MB)
Processed batch #5 (approx. memory used: ~100MB)
Processed batch #6 (approx. memory used: ~120MB)
Processed batch #7 (approx. memory used: ~140MB)
Processed batch #8 (approx. memory used: ~160MB)
```

Run this a few times after a pause, and as the self-healing occurs, you'll see the `CREATED` and `STATUS` counters reset, as well as the `MEM USAGE` stat.  
The log output will vary but you'll hopefully see a split relatively quickly, where the log "resets" as a new container is launched.
