

# Workshop 5

Welcome to the Unit 5 Skills Application workshop.  



## Scenario

You are managing a local 2-node Kubernetes cluster (one control plane node, one worker node) which is currently serving a live Nginx web deployment.  
A critical security patch must be applied to the worker node's underlying operating system.  
You job is to remove the problematic worker node from service for patching, whilst minimising application downtime.  
Once the original worker node is patched, you will then return it to active service.




## Prep: Familiarise yourself

Your task consists of the following provided files:  

* `deploy.sh`: A wrapper around the `kubectl` commands to handle (re)deployment of the Nginx application from scratch.
* `nginx.yaml`: The depoyment manifest file for Nginx. This will be explained below.
* `monitor.sh`: A basic monitoring script to check a response is received from the Nginx deployment.
* `patch.sh`: A patch script, which handles the various steps required when patching a running Worker node.

Have a quick scan through these to gain a rough understanding of what each file does.

### `nginx.yaml`

The manifest for this task is more involved than what you used in Unit 4.  
You are not expected to fully understand the intricacies of this, but for your understanding, here is a brief explanation of the three components deployed:  

* **Deployment:** Requests 4 replicas of an Nginx web server and defines a RollingUpdate strategy. This guarantees the cluster will attempt to maintain availability during changes. It also includes a readiness probe so traffic is only routed to healthy containers.
* **Service:** Configures a NodePort (`30080`) to expose the web server externally, providing a stable IP anchor regardless of how many times the underlying Pods are destroyed and recreated. Essentially, you connect to `30080` on the host which connects you to this service, which in turn routes you to any of the active Nginx pods in service.
* **PodDisruptionBudget (PDB):** Dictates that a minimum of 3 Pods must remain available at all times. This ensures that when kubernetes rebalances pods across nodes, it will attempt to keep this minimum active in order to keep service availability as high as possible.


### `deploy.sh`

This is similar to the previous file in Unit 4, however it has one important addition:  
`kubectl taint nodes minikube node-role.kubernetes.io/control-plane:NoSchedule --overwrite=true`.  

The `taint` command is used against nodes to prevent resource deployments to them unless explicitly configured.  
This is common to ensure stability of the primary Control Plane node(s) and in this task, will ensure the Nginx application only deploys to our Worker nodes.


### `monitor.sh`

You are expected to keep this script running actively in a separate terminal window as you work through the task.  
It extracts the static cluster IP from minikube, then repeatedly polls the Nginx service on port `30080`, outputting whether a stable connection is achieved.  

We will use this to prove service availability throughout the task.




## Task 1: Initialise the cluster

The cluster is prepared for you, but you need to start it with `minikube start`. Do this now.  
Your output should appear similar to the following:  

```sh
😄  minikube v1.38.1 on Ubuntu 24.04 (vbox/amd64)
✨  Using the docker driver based on existing profile
👍  Starting "minikube" primary control-plane node in "minikube" cluster
🚜  Pulling base image v0.0.50 ...
🔄  Restarting existing docker container for "minikube" ...
🐳  Preparing Kubernetes v1.35.1 on Docker 29.2.1 ...
🌟  Enabled addons: 
🔎  Verifying Kubernetes components...

👍  Starting "minikube-m02" worker node in "minikube" cluster
🚜  Pulling base image v0.0.50 ...
🔄  Restarting existing docker container for "minikube-m02" ...
🌐  Found network options:
    ▪ NO_PROXY=192.168.49.2
🐳  Preparing Kubernetes v1.35.1 on Docker 29.2.1 ...
    ▪ env NO_PROXY=192.168.49.2
🔎  Verifying Kubernetes components...
🏄  Done! kubectl is now configured to use "minikube" cluster and "default" namespace by default
```

Did you spot the addition from Unit 4? There's a whole extra node: **minikube-m02**!  
Now run `kubectl get nodes` and your output should appear as follows:  

```sh
NAME           STATUS   ROLES           AGE     VERSION
minikube       Ready    control-plane   48m     v1.35.1
minikube-m02   Ready    <none>          47m     v1.35.1
```

This shows that both our nodes are `Ready` and that the `minikube` default node is earmarked as the `control-plane` node.  
Whilst no role is explicitly applied to the other, it defaults to being a Worker.  

Now open a separate terminal (if you haven't already) and run `bash ./monitor.sh`.  
Initially this will fail and you will see similar to:  

```sh
Sending continuous traffic to http://192.168.49.2:30080...
Press Ctrl+C to stop.
15:30:52 - FAILURE: Service returned HTTP 000
15:30:53 - FAILURE: Service returned HTTP 000
```

This is expected!  
Now we'll deploy the initial Nginx application: `bash ./deploy.sh`.  
Once this has completed, your monitoring script should flip to the following:  

```sh
15:31:30 - FAILURE: Service returned HTTP 000
15:31:31 - FAILURE: Service returned HTTP 000
15:31:33 - SUCCESS: Received HTTP 200
15:31:33 - SUCCESS: Received HTTP 200
```

This means your application is deployed successfully!  

As a final check, you run `kubectl get pods -o wide --namespace web-app` and you should see:  

```sh
  NAME                               READY   STATUS    RESTARTS   AGE   IP           NODE           NOMINATED NODE   READINESS GATES
nginx-deployment-7fccb6d74-47pz2   1/1     Running   0          15s   10.244.1.7   minikube-m02   <none>           <none>
nginx-deployment-7fccb6d74-68qhj   1/1     Running   0          15s   10.244.1.5   minikube-m02   <none>           <none>
nginx-deployment-7fccb6d74-nd25h   1/1     Running   0          15s   10.244.1.4   minikube-m02   <none>           <none>
nginx-deployment-7fccb6d74-pnfd2   1/1     Running   0          15s   10.244.1.6   minikube-m02   <none>           <none>
```
This output shows the expected **4** nginx pods running and all of them on `minikube-m02`, our sole Worker.




## Task 2: Get ready to patch

As your job is to patch the existing `minikube-m02` Worker node whilst maintaining uptime, we first need to expand the node count.  
To do so in Minikube, run `minikube node add`. This will add a new node as below:

```sh
😄  Adding node m03 to cluster minikube as [worker]
👍  Starting "minikube-m03" worker node in "minikube" cluster
🚜  Pulling base image v0.0.50 ...
🔥  Creating docker container (CPUs=2, Memory=2048MB) ...
🐳  Preparing Kubernetes v1.35.1 on Docker 29.2.1 ...
🔎  Verifying Kubernetes components...
🏄  Successfully added m03 to minikube!
```

Re-run `kubectl get nodes` and you should now see:  

```sh
NAME           STATUS   ROLES           AGE     VERSION
minikube       Ready    control-plane   48m     v1.35.1
minikube-m02   Ready    <none>          47m     v1.35.1
minikube-m03   Ready    <none>           2m     v1.35.1
```

That's it, we now have `minikube-m03` available to use for future applications!  

At this time, no auto-rebalancing should have occurred, so if your re-run `kubectl get pods -o wide --namespace web-app` you should continue to see the required **4** pods on the existing `minikube-m02` Worker.


## Task 3: Time to patch (safely)!

Now that we have our backup Worker node `minikube-m03` available, the first job is to cause the Nginx application to run solely from it.  
To do so we need to run 2 new `kubectl` commands:  
* `kubectl cordon <node>`: This flags the node as unusable, meaning no further resources can be scheduled to run on the node.
* `kubectl drain <node> --ignore-daemonsets --force`: This drains any running resources from the node, either removing them from the system or causing them to failover.

So let's begin.  
First, run `kubectl cordon minikube-m02`.  
Once this command completes, run `kubectl get nodes`.  
Your output should appear as follows:  
```sh
NAME           STATUS                     ROLES           AGE    VERSION
minikube       Ready                      control-plane   50m    v1.35.1
minikube-m02   Ready,SchedulingDisabled   <none>          49m    v1.35.1
minikube-m03   Ready                      <none>           4m    v1.35.1
```

Note that `SchedulingDisabled` now appears next to `minikube-m02`, preventing additional deployments.  
Also, you should observe that your monitoring script still shows the application as running successfully!  

Now it's time to drain the applications to the new node.  
Whilst we do this, continue to observe the monitoring script.  
Run `kubectl drain minikube-m02 --ignore-daemonsets --force` now.  
What have you observed?  

Firstly, the monitoring script should have continued outputting successfully.  
Secondly, you should have noted your output appears similar to:  

```sh
node/minikube-m02 already cordoned
evicting pod web-app/nginx-deployment-d8dd5b9d5-bpm7v
evicting pod web-app/nginx-deployment-d8dd5b9d5-6j76c
evicting pod web-app/nginx-deployment-d8dd5b9d5-7n4sg
evicting pod web-app/nginx-deployment-d8dd5b9d5-9k9tb
pod/nginx-deployment-d8dd5b9d5-9k9tb evicted
evicting pod web-app/nginx-deployment-d8dd5b9d5-bpm7v
evicting pod web-app/nginx-deployment-d8dd5b9d5-6j76c
evicting pod web-app/nginx-deployment-d8dd5b9d5-7n4sg
evicting pod web-app/nginx-deployment-d8dd5b9d5-bpm7v
evicting pod web-app/nginx-deployment-d8dd5b9d5-6j76c
evicting pod web-app/nginx-deployment-d8dd5b9d5-7n4sg
evicting pod web-app/nginx-deployment-d8dd5b9d5-bpm7v
evicting pod web-app/nginx-deployment-d8dd5b9d5-6j76c
evicting pod web-app/nginx-deployment-d8dd5b9d5-7n4sg
evicting pod web-app/nginx-deployment-d8dd5b9d5-bpm7v
evicting pod web-app/nginx-deployment-d8dd5b9d5-6j76c
evicting pod web-app/nginx-deployment-d8dd5b9d5-7n4sg
evicting pod web-app/nginx-deployment-d8dd5b9d5-bpm7v
evicting pod web-app/nginx-deployment-d8dd5b9d5-6j76c
evicting pod web-app/nginx-deployment-d8dd5b9d5-7n4sg
pod/nginx-deployment-d8dd5b9d5-7n4sg evicted
evicting pod web-app/nginx-deployment-d8dd5b9d5-6j76c
evicting pod web-app/nginx-deployment-d8dd5b9d5-bpm7v
pod/nginx-deployment-d8dd5b9d5-6j76c evicted
evicting pod web-app/nginx-deployment-d8dd5b9d5-bpm7v
pod/nginx-deployment-d8dd5b9d5-bpm7v evicted
node/minikube-m02 drained
```
You can see from this that pods are being `evicted` (or removed) from `minikube-m02`.  
Finally, re-run `kubectl get pods -o wide --namespace web-app` and you should again observe the **4** required pods but this time solely running on `minikube-m03`:  

```sh
NAME                               READY   STATUS    RESTARTS   AGE   IP           NODE           NOMINATED NODE   READINESS GATES
nginx-deployment-d8dd5b9d5-5wx9t   1/1     Running   0          13s   10.244.4.9   minikube-m03   <none>           <none>
nginx-deployment-d8dd5b9d5-9vvsk   1/1     Running   0          28s   10.244.4.6   minikube-m03   <none>           <none>
nginx-deployment-d8dd5b9d5-jdt8k   1/1     Running   0          18s   10.244.4.8   minikube-m03   <none>           <none>
nginx-deployment-d8dd5b9d5-nfwbz   1/1     Running   0          28s   10.244.4.7   minikube-m03   <none>           <none>
```

Congratulations! You've just completed a (hopefully!) zero-downtime rolling deployment within Kubernetes!  
At this point, you can now perform whatever patching an maintenance tasks you need on `minikube-m02` without risking service disruption.




## Task 4: Restoring the node for high availability

Let's assume your patching work is complete on `minikube-m02`.  
That means it's time to restore it to service!  
But as we've a successfully running `minikube-m03`, do we really need to remove that?  
If we leave it in place and _also_ restore `minikube-m02`, we'll have a highly available service!  

So let's do just that!  
Run `kubectl uncordon minikube-m02` to return the node to active service.  
You can confirm this with `kubectl get nodes` which should appear as follows:  

```sh
NAME           STATUS   ROLES           AGE    VERSION
minikube       Ready    control-plane   111m   v1.35.1
minikube-m02   Ready    <none>          110m   v1.35.1
minikube-m03   Ready    <none>          113s   v1.35.1
```

That's it! `minikube-m02` is back `Ready` to accept scheduled activity.  



## Task 5: Creating a patch script

Now that you understand the commands necessary for performing this job, it's time to add a bit of CI/CD to it, as would usually be the case.  

Complete the provided `patch.sh` script with the commands you have previously used.  
You can test the run with `bash ./patch.sh`, which should appear similar to:

```sh
Cordoning minikube-m02 to prevent new workloads from being scheduled...
  | node/minikube-m02 cordoned

Verifying node status (look for SchedulingDisabled)...
  | NAME           STATUS                     ROLES           AGE    VERSION
  | minikube       Ready                      control-plane   110m   v1.35.1
  | minikube-m02   Ready,SchedulingDisabled   <none>          109m   v1.35.1
  | minikube-m03   Ready                      <none>          95s    v1.35.1

Draining minikube-m02 to safely evict running Pods...
  | node/minikube-m02 already cordoned
  | evicting pod web-app/nginx-deployment-d8dd5b9d5-x4r4g
  | evicting pod web-app/nginx-deployment-d8dd5b9d5-b5fkg
  | pod/nginx-deployment-d8dd5b9d5-x4r4g evicted
  | evicting pod web-app/nginx-deployment-d8dd5b9d5-b5fkg
  | pod/nginx-deployment-d8dd5b9d5-b5fkg evicted
  | node/minikube-m02 drained

Waiting for replacment Pods to be scheduled and Running...
  | pod/nginx-deployment-d8dd5b9d5-5wx9t condition met
  | pod/nginx-deployment-d8dd5b9d5-9vvsk condition met
  | pod/nginx-deployment-d8dd5b9d5-jdt8k condition met
  | pod/nginx-deployment-d8dd5b9d5-nfwbz condition met
All pods have been migrated to other Worker nodes.
You may now perform OS patches on minikube-m02.

Node status:
  | NAME           STATUS                     ROLES           AGE    VERSION
  | minikube       Ready                      control-plane   111m   v1.35.1
  | minikube-m02   Ready,SchedulingDisabled   <none>          110m   v1.35.1
  | minikube-m03   Ready                      <none>          110s   v1.35.1

Pod status:
  | NAME                               READY   STATUS    RESTARTS   AGE   IP           NODE           NOMINATED NODE   READINESS GATES
  | nginx-deployment-d8dd5b9d5-5wx9t   1/1     Running   0          10s   10.244.4.9   minikube-m03   <none>           <none>
  | nginx-deployment-d8dd5b9d5-9vvsk   1/1     Running   0          25s   10.244.4.6   minikube-m03   <none>           <none>
  | nginx-deployment-d8dd5b9d5-jdt8k   1/1     Running   0          15s   10.244.4.8   minikube-m03   <none>           <none>
  | nginx-deployment-d8dd5b9d5-nfwbz   1/1     Running   0          25s   10.244.4.7   minikube-m03   <none>           <none>

Press ENTER the patches are applied to minikube-m02... 

Continuing...
Returning the patched node to active service...
  | node/minikube-m02 uncordoned

Node maintenance complete! Verify node is Ready and schedulable:
  | NAME           STATUS   ROLES           AGE    VERSION
  | minikube       Ready    control-plane   111m   v1.35.1
  | minikube-m02   Ready    <none>          110m   v1.35.1
  | minikube-m03   Ready    <none>          113s   v1.35.1

Current pod status:
  | NAME                               READY   STATUS    RESTARTS   AGE   IP           NODE           NOMINATED NODE   READINESS GATES
  | nginx-deployment-d8dd5b9d5-5wx9t   1/1     Running   0          13s   10.244.4.9   minikube-m03   <none>           <none>
  | nginx-deployment-d8dd5b9d5-9vvsk   1/1     Running   0          28s   10.244.4.6   minikube-m03   <none>           <none>
  | nginx-deployment-d8dd5b9d5-jdt8k   1/1     Running   0          18s   10.244.4.8   minikube-m03   <none>           <none>
  | nginx-deployment-d8dd5b9d5-nfwbz   1/1     Running   0          28s   10.244.4.7   minikube-m03   <none>           <none>
```

If you would like to see proof of the high availability aspect, run `bash ./deploy.sh`.  
This will delete and recreate the Nginx deployment for you, but as we now have the extra worker, you should see Pods balanced across both.  
Once the script completes, re-run `kubectl get pods -o wide --namespace web-app` and your output should show both nodes being used, similar to:  

```sh
REDEPLOY (mixed nodes)
NAME                               READY   STATUS    RESTARTS   AGE   IP            NODE           NOMINATED NODE   READINESS GATES
nginx-deployment-7fccb6d74-c7g76   1/1     Running   0          16s   10.244.2.7    minikube-m03   <none>           <none>
nginx-deployment-7fccb6d74-n25l2   1/1     Running   0          16s   10.244.1.56   minikube-m02   <none>           <none>
nginx-deployment-7fccb6d74-rh7pc   1/1     Running   0          16s   10.244.1.57   minikube-m02   <none>           <none>
nginx-deployment-7fccb6d74-w7kbg   1/1     Running   0          16s   10.244.2.6    minikube-m03   <none>           <none>
```
