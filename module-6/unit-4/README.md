

# Workshop 4

Welcome to the Unit 4 Skills Application workshop.  



## Scenario

This machine runs a lightweight Kubernetes cluster known as `minikube`.  
A colleague has attempted to develop and deploy a highly available Nginx web server, but it is currently offline.  
Your task is to investigate the cluster state, identify the configuration error, update the declarative manifest, and verify the successful rollout of the service.




## Prep: Familiarise yourself

Your task consists of the following provided files:  

* `deploy.sh`: A wrapper around the `kubectl` commands to handle (re)deployment of the nginx application.
* `nginx.yaml`: The depoyment manifest file for nginx.

Have a quick scan through these to gain a rough understanding of what each file does.

### Kubernetes Deployments
As a DevOps engineer, you will use Kubernetes Deployment manifests as the declarative blueprints that enforce immutable architecture in your production environments.  
Instead of manually starting and stopping containers, these YAML files allow you to define the exact desired state of your application and let the cluster orchestrate the rest.  
Explaining how these function in detail is beyond the scope of this task but you can instead review the documentation in your own time at https://kubernetes.io/docs/concepts/workloads/controllers/deployment/.  

However, here is a brief breakdown of the core components you will have noticed in `nginx.yaml`:  

* **Metadata:** This section defines the name and labels for your deployment, allowing Kubernetes to easily organise and identify your workloads across vast enterprise clusters.
* **Replicas:** You explicitly declare how many identical instances (Pods) of your application must be running at all times to handle user traffic and guarantee high availability.
**Selector:** This acts as a targeting mechanism. It tells the Deployment controller exactly which Pods it is responsible for managing based on specific matching labels.
**Template:** This is the immutable blueprint for the Pod itself. It specifies the exact container image to pull (e.g. your application code), the internal ports to open, and the strict CPU or memory limits required to protect the host infrastructure.




## `kubectl` Primer

If you have never interacted with Kubernetes before, the environment can feel abstract because you no longer interact with raw servers or standalone Docker containers.  
Instead, you communicate exclusively with the Kubernetes Control Plane using a command-line tool called `kubectl` (pronounced "kube-control").  

This tool is your primary interface for querying cluster health, deploying infrastructure, and troubleshooting failures.  
Here are the foundational commands every DevOps engineer uses daily:  

### Surveying the Landscape (`kubectl get`)
* **Purpose:** Lists the active resources within your cluster. It provides a high-level overview of what is currently running, pending, or failing.
* **Example:** `kubectl get pods` will list all application instances.
* **Example:** `kubectl get all` will list Pods, Deployments, and networking Services in your current environment.

### Deep Diagnostics (`kubectl describe`)
* **Purpose:** Queries the Kubernetes API for detailed metadata and a chronological history of orchestration events for a specific resource. This is your primary troubleshooting tool for deployment failures.
* **Example:** `kubectl describe pod my-web-app` will output configuration details and, crucially, an "Events" section detailing exactly why the cluster might be struggling to start the container.

### Applying Immutable Configurations (`kubectl apply`)
* **Purpose:** Submits a declarative YAML manifest (your blueprint) to the cluster. This command tells Kubernetes to create or update resources to match your exact code definition.
* **Example:** kubectl apply -f frontend-deployment.yaml will command the orchestration engine to build the infrastructure exactly as defined in the file.

### Reading Application Errors (`kubectl logs`)
* **Purpose:** Streams the standard output and standard error from the application running inside the container. You use this when the orchestration is healthy, but the application code itself is crashing.
* **Example:** `kubectl logs my-web-app` will show the internal application logs, e.g. a missing database connection string.

For a comprehensive list of commands, you can bookmark the official Kubernetes Quick Reference guide: https://kubernetes.io/docs/reference/kubectl/quick-reference/

---

## Mastering the Kubernetes CLI
Before deploying anything, you must understand how to ask the cluster for information.  
A common mistake for beginners is running `kubectl get all`.  
While this sounds useful, it dumps every internal networking rule, background service, and pod into your terminal without clear context, creating overwhelming noise.  

Instead, DevOps engineers query specific resource types and use **Namespaces**.  
A namespace is a logical divider within your cluster. Imagine an office building: the cluster is the building, and namespaces are the secure, individual offices.  
If you do not specify an office (namespace), Kubernetes assumes you are looking in the public lobby (the `default` namespace), which is often empty.  

**Essential `kubectl` Commands**  

| Command | Purpose | Real-World Example |
| -- | -- | -- |
| `kubectl get namespaces` | Lists all logical dividers in the cluster. | `kubectl get namespaces` |
| `kubectl get pods -n <name>` | Shows the running containers in a specific namespace. | `kubectl get pods -n production-web` |
| `kubectl get deployments -n <name>` | Shows the desired vs actual state of your applications. | `kubectl get deployments -n production-web` |
| `kubectl describe pod <pod-name> -n <name>` | Extracts the chronological event log for a specific pod to diagnose failures. | `kubectl describe pod nginx-abc123 -n production-web` |
| `kubectl apply -f <file.yaml>` | Submits a declarative configuration file to the cluster to create or update infrastructure. | `kubectl apply -f nginx-deployment.yaml` |




## Task 1: Surveying the Cluster State

First, let's start the local cluster that's been pre-installed for you in `minikube`, by running `minikube start`.  
Next, run `bash ./deploy.sh` to deploy the reportedly broken application to the cluster.  
This script performs the following commands:  
* `kubectl delete deployment nginx-web --ignore-not-found=true`: deletes any existing deployment named `nginx-web`.
* `kubectl create namespace web-app --dry-run=client -o yaml | kubectl apply -f -`: creates the namespace `web-app` if it does not already exist.
* `kubectl apply -f ${SCRIPT_DIR}/nginx.yaml`: applies the manifiest file for the `nginx-web` deployment, deploying the resources as configured.

Now we need to inspect what's happening...  

Let's start with `kubectl get pods`.  
Your output will show `No resources found in default namespace.` - but why?  

This is because the application is configured to deploy into a secure, isolated namespace named `web-app`.  
Run `kubectl get namespaces` to view the logical dividers in your cluster and you will spot the `web-app` namespace.  
_N.B. You will also see the `default` namespace and a number of others that form the core of a Kubernetes cluster._  

To see what is actually happening with the application, run `kubectl get pods --namespace web-app`.  
This time you should see an output similar to:  
```sh
NAME                                   READY   STATUS             RESTARTS   AGE
nginx-web-7f4fb7fc5d-fs4n7   0/1     ErrImagePull       0          3m19s
nginx-web-7f4fb7fc5d-qd7pn   0/1     ErrImagePull       0          3m19s
nginx-web-7f4fb7fc5d-tr4ll   0/1     ImagePullBackOff   0          3m19s
```

By targeting the correct namespace, you can now see the failing infrastructure.  

You should see three pods stuck in either of these states:
* `ErrImagePull`: this status shows there is an error encountered pulling a container image from the specified source.
* `ImagePullBackOff`: after a pull error, this status is entered which is a pause before a reattempt (up until the configured maximum). This allows for potential fixes to occur, for instance if this was a simple network error.

Both these failure states means the Kubernetes control plane is working perfectly, but the worker node cannot download the required container image from the registry for some reason.  
This can range from a configuration error to networking issue or something else.  
For this example, we're going to find out why!  

**Note down the exact name of one of these failing pods (e.g. `nginx-web-xyz123`) before continuing.**




## Task 2: Diagnosing the Root Cause

To find out why the image download is failing, we need to read the cluster's internal logs.  
Run `kubectl describe pod <your-pod-name> -n web-app`.  

At the very bottom of the output you will find the `Events` list, which sould look similar to:
```sh
Events:
  Type     Reason     Age                 From               Message
  ----     ------     ----                ----               -------
  Normal   Scheduled  105s                default-scheduler  Successfully assigned web-app/nginx-web-7f4fb7fc5d-g6n2b to minikube
  Normal   Pulling    23s (x4 over 104s)  kubelet            spec.containers{nginx}: Pulling image "nginxx:1.31.4"
  Warning  Failed     22s (x4 over 102s)  kubelet            spec.containers{nginx}: Failed to pull image "nginxx:1.31.4": Error response from daemon: pull access denied for nginxx, repository does not exist or may require 'docker login': denied: requested access to the resource is denied
  Warning  Failed     22s (x4 over 102s)  kubelet            spec.containers{nginx}: Error: ErrImagePull
  Normal   BackOff    10s (x5 over 101s)  kubelet            spec.containers{nginx}: Back-off pulling image "nginxx:1.31.4"
  Warning  Failed     10s (x5 over 101s)  kubelet            spec.containers{nginx}: Error: ImagePullBackOff
```

You will see a warning indicating a failure to resolve or pull the image `nginxx:1.31.4`, as seen in this line:  
```sh
Warning  Failed     22s (x4 over 102s)  kubelet            spec.containers{nginx}: Failed to pull image "nginxx:1.31.4": Error response from daemon: pull access denied for nginxx, repository does not exist or may require 'docker login': denied: requested access to the resource is denied
```

The issue is therefore not a complex network crash, but rather a simple configuration error in the deployment blueprint - i.e. a typo!




## Task 3: The Immutable Fix

In legacy environments, an engineer might opt to log into a broken server to force a software (re)installation.  
However, this creates _configuration drift_ as the live environment will not be in sync with coded configuration.  
You must **never** attempt to fix the live, broken pod in a Kubernetes setup!  

Instead, open the `nginx.yaml` manifest file and locate the `image:` key under the `containers` specification.  
Remove the extra "`x`" so it reads `nginx:1.31.4`, then save and exit the file.  

Now that you've have corrected the manifest we need to redeploy it.  

Run `kubectl apply -f nginx.yaml`.  
The orchestration engine will instantly detect the change, abandon the broken replica set, and spin up fresh containers.  

To verify your fix is working, run `kubectl get pods -n web-app -w`.  
_N.B. The `-w` flag puts your terminal into **watch mode**, allowing you to observe the new pods successfully transitioning into a healthy `Running` state in real-time._  

Your output should eventually appear similar to:
```sh
NAME                         READY   STATUS    RESTARTS   AGE
nginx-web-65556b8cd4-8l4cv   1/1     Running   0          7s
nginx-web-65556b8cd4-ftskm   1/1     Running   0          5s
nginx-web-65556b8cd4-p7dtf   1/1     Running   0          15s
```

Congratulations! Your deployment is now healthy!  
Press `Ctrl+C` to exit watch mode once ready.  
