# Workshop 1

## Scenario

You are logged into an Ubuntu Linux host that is running a traditional background web service directly on the OS, alongside a modern containerised web service.  

Your task is to investigate how these two processes interact with the host kernel, simulate an infrastructure failure, and observe how immutability impacts data recovery.

The traditional web service runs with a _process name_ of **native-web** which runs locally on port **8000**.  
The containerised web service runs with a _container name_ of **container-web** which is accessible locally via port **8080**.


## Prep: Start the web servers

First, let's ensure both servers are running!  

Execute `sudo systemctl status native-web` and ensure it is running.  
If not, simply start it with `sudo systemctl start native-web` then repeat the `status` check.  

Next, run `docker run -d --name container-web -p 8080:80 nginx:1.30.4`.  
You can verify this is running correctly with `docker ps`.

## Verify: Ensure the web servers are accessible

Before proceeding, you'll first ensure you can view the web server output for both in your web browser.  

First, open `firefox`.  
Browse to the native server at `http://localhost:8000`.  
This should present a **Directory Listing** page with a `userdata.html` path.  
Browse to that path and you'll see an output of `User Data 101`.  

In a separate tab, browse to the containerised server at `http://localhost:8080`.  
This should present the nginx welcome page.  
If you attempt to browse to the similar `userdata.html` path here though, you will encounter a `404 Not Found` error as the data has not been added to the application!


## Task 1: Investigating process isolation

As a DevOps engineer, understanding how processes are safely isolated from the host operating system is a fundamental concept when building an immutable architecture.  

Traditional virtual machines run applications natively, spreading processes directly across the host, whereas containers strictly isolate their processes.  
In this task, you will visually inspect the parent-child relationships of the running services to prove this isolation.

1. Open your terminal
1. Run the following command `ps -afx | grep -E "python3|nginx|containerd-shim"` to locate the visual process trees for both the native web service and the containerised web service.

---

Your output should look something similar to:  

```sh
  11057 ?        Sl     1:14 /usr/bin/containerd-shim-runc-v2 -namespace moby -id e6dc14920b39868b3ad1eb6a9a661f455a5ace20daf9e037d625c6ac5bed4ff5 -address /run/containerd/containerd.sock
  11082 ?        Ss     0:00  \_ nginx: master process nginx -g daemon off;
  11145 ?        S      0:00      \_ nginx: worker process
  11146 ?        S      0:00      \_ nginx: worker process
  11611 ?        Ss     0:00 /usr/bin/python3 /opt/native-web/server.py
```

You can verify the container process matches by running `docker ps`, which will look similar to:
```sh
e6dc14920b39   nginx:1.30.4   "/docker-entrypoint.…"   28 minutes ago   Up 28 minutes   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   container-web
```

In the above example, you can see the `containerd-shim-runc-v2` matches the start of the `container-web` id (you can run `docker ps --no-trunc` for the full output if you want to thoroughly check).  
Ensure you can spot the same on your machine!

From the `ps -afx` you can observe that:  
1. The `native-web` server runs directly on the OS (it is not _nested_, it is "top-level")
1. The `nginx` `container-web` server is nested within the top-level `containerd-shim` process

his visual nesting provides clear proof of ***process isolation***.  
For a DevOps engineer, this demonstrates exactly how the container engine acts as a secure boundary between your immutable application and the underlying mutable host system, which is a foundational requirement for safe and reliable deployments.


## Task 2: Manual Patching

To understand the risks associated with immutable infrastructure, we must simulate active user traffic writing data to our applications.  
By injecting dummy data, you can track exactly how each hosting method handles state.

Reminder:
* Viewing `http://localhost:8000/userdata.html` outputs `User Data 101` from the native web server
* Viewing `http://localhost:8080/userdata.html` outputs `404 Not Found` from the containerised web server

Run `echo "<h1>User Data 555</h1>" > /opt/native-web/data/userdata.html`.  
Refresh your native web server output - what do you observe? It has changed to display `User Data 555`!  
This clearly shows the _mutability_ of this file and how it has now been changed.

Run `docker exec container-web sh -c 'echo "<h1>User Data 555</h1>" > /usr/share/nginx/html/userdata.html'`.  
Refresh your containerised web server output - what do you observe? It has also changed to display `User Data 555`!  
This clearly shows the _mutability_ of the underlying container that has been accessed and how it has now been changed.

However, next we will see **immutability** in action...


## Task 3: Updating Infrastructure

In a modern Continuous Integration and Continuous Deployment environment, servers are **not** manually patched.  
They are instead **destroyed and replaced entirely**.  

You will now execute a routine update to see how the two different services react to being restarted or replaced.  

To simulate forcefully destroying and replacing both servers, you will do the following:  

**Native Server:**  
`sudo systemctl restart native-web` to perform a service _restart_.

**Containerised Server:**  
```sh
docker stop container-web
docker rm container-web
docker run -d --name container-web -p 8080:80 nginx:1.30.4
```
This performs a full _destroy and recreate_.  
N.B. For future reference, you can combine the `stop` and `rm` instructions by adding `--rm` to the `docker run` command, which causes a container to be removed when stopped. (Only do this when you are certain it does not need to persist however!)  

If you also run `docker ps`, you can see that the ID of the running process has changed (and you can see it is a newly launched from the `CREATED` field).


## Task 4: Final check

The update from task 3 is complete, and the services are back online.  
Now, you must verify if the customer data survived the routine lifecycle event.

Refresh and review the `/userdata.html` output of your web servers in your browser. What do you observe?

**Native Server:**  
As this has simply restarted within the same OS, your output continues to be the amended `User Data 555`.  
This demonstrates the danger of manual patching on mutable infrastructure.  
What if an error had been made, or worse, mutliple errors made? The entire server may have been irretrievably corrupted!

**Containerised Server:**  
Since you have completely replaced the running service with the original build. your output should have reverted to `404 Not Found`. But why?  
When you made the change in task 2, you changed the running process, but the new replacement is from the original _static_ build, which is **immutable**.  
This means that had a breaking change been made, recovery is simple!  

Similarly, the process for forward releases and rollback make this much more straightforward when using immutable processes.

Finally, run the following commands to observe how the created/updated files have persisted beyond their relative redeployments:  
* **Native Server:** `cat /opt/native-web/data/userdata.html` _(This continues to exist and has the updated data.)_
* **Containerised Server:** `docker exec container-web cat /usr/share/nginx/html/userdata.html` _(This file no longer exists.)_
