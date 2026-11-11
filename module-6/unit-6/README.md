

# Workshop 6

Welcome to the Unit 6 Skills Application workshop.  



## Scenario

You are logged into an Ubuntu VM that simulates a CI/CD runner where a deployment bash script (`deploy.sh`) is scheduled to run, but it is constantly failing.  
Upon review, you suspect the previous engineer attempted to patch a running container rather than replacing it as per immutability best practice.  
You've also found that the script is failing to authenticate with the local Docker registry and cannot therefore pull any updated images (likely why the engineer performed an in-live patch!).  
Your task is to diagnose the pipeline output, rewrite the script to follow immutable deployment practices, and successfully deploy the updated container.  

The end result should be a successfully running container with a positive health check on `http://localhost/health`.  
There should also be a newer version of the application running and verifiable.




## Prep: Familiarise yourself

Your task consists of the following provided files:  

* `app.py`: A simple Python application that is being deployed.
* `build.sh`: An incomplete build script for the application.
* `deploy.sh`: An invalid script to orchestrate deploying the application.
* `Dockerfile`: The image build configuration for the application.
* `requirements.txt`: The required application packages. 

Have a quick scan through these to gain a rough understanding of what each file currently does.




## Task 1: Deploying a Docker registry

Before we begin, we need to set up and secure a local Docker registry so that we can simulate authentication.  

First, run:  

```sh
docker run -d \
  -p 5000:5000 \
  --restart=always \
  --name local-registry \
  registry:3.1.1
```
This command boots our local registry on port `5000` which you can verify with `docker ps`:  

```sh
CONTAINER ID   IMAGE            COMMAND                  CREATED          STATUS         PORTS                                         NAMES
67fb9946fa5b   registry:3.1.1   "/entrypoint.sh /etc…"   10 seconds ago   Up 9 seconds   0.0.0.0:5000->5000/tcp, [::]:5000->5000/tcp   local-registry

```

Now try and pull the `hello-world` image with: `docker pull localhost:5000/hello-world:latest`.  
_N.B. This image won't exist as it's a new registry but that's not what we're testing..._  

You should see the following repsonse:  
```sh
Error response from daemon: failed to resolve reference "localhost:5000/hello-world:latest": localhost:5000/hello-world:latest: not found
```

**Q. Can you identify the issue we've encountered?**  

Consider this for a moment and we'll discuss it on the next page.




# Task 2: Securing the local Docker registry

A. _We didn't pass any authentication whatsover!_  

This means that anything in our newly deployed registry is "public" and not secured at all.  
Not good!  

To remedy this, we'll now introduce some basic authentication, adding  the following credentials:  

| Username | Password |
| -- | -- |
| `doe-learner` | `m6u6-login!` |

First, remove your existing registry:  

```sh
docker stop local-registry
docker rm local-registry
```

Next, generate the basic auth file required for the registry to use:  

```sh
# Create a local 'auth' directory
mkdir -p $(pwd)/auth

# Use the 'httpd' container to generate a valid 'htpasswd' file for our credentials
docker run --rm \
  --entrypoint htpasswd \
  httpd:2.4.68 -Bbn doe-learner m6u6-login! > $(pwd)/auth/htpasswd
```

Finally, deploy a new registry with basic authentication enabled:  

```sh
docker run -d \
  --name local-registry \
  -p 5000:5000 \
  -v "$(pwd)/auth:/auth" \
  -e REGISTRY_AUTH=htpasswd \
  -e REGISTRY_AUTH_HTPASSWD_REALM="Registry Realm" \
  -e REGISTRY_AUTH_HTPASSWD_PATH=/auth/htpasswd \
  registry:3.1.1
```

Ensure the registry is running with `docker ps` once again.  

Now retry pulling the `hello-world` image with: `docker pull localhost:5000/hello-world:latest`.  
You should now see the following repsonse:  
```sh
Error response from daemon: failed to resolve reference "localhost:5000/hello-world:latest": pull access denied, repository does not exist or may require authorization: authorization failed: no basic auth credentials
```

Congratulations - you've just deployed a secure Docker registry!  
Now we can move onto the main deployment task.




# Task 3: Diagnosing the failures

Run `bash ./deploy.sh` to run the current deployment script.  
Your output will appear as follows:  

```sh
=== Starting deployment for checkout-service ===

Pulling container image from local registry: localhost:5000/checkout-service:v1.0.0...
Error response from daemon: failed to resolve reference "localhost:5000/checkout-service:v1.0.0": pull access denied, repository does not exist or may require authorization: authorization failed: no basic auth credentials
```

What does this tell you?  

Our first issue is that we're not logged into the local repository, hence the `authorization failed` error!  
Therefore our first fix is to login.  

To login to a Docker registry with the `docker` binary, you run the following command:  
```sh
echo "wrong-pass" | docker login localhost:5000 --username wrong-user --password-stdin
```
_N.B. The `echo "wrong-pass` is for demonstration, in a live environment you would inject this from a secret store, and likely the `--username` value too!_

This command logs you in using the provided username, and the password from `stdin`.  
Reading from `stdin` is preferred, as otherwise you would be potentially exposing the password if you were to use `--password "wrong-pass"`.  

As an example, run the above command. Your output will appear as:  

```sh
Error response from daemon: login attempt to http://localhost:5000/v2/ failed with status: 401 Unauthorized
```

Now fix the command so we're using the credentials we previously configured:  

| Username | Password |
| -- | -- |
| `doe-learner` | `m6u6-login!` |

Try the command again. This time you should see:  

```sh
Login Succeeded
```

---

Now that you have the correct command, let's add this to our deployment script.  
First, add the credentials where appropriate:  

```sh
REGISTRY_USER="doe-learner"
REGISTRY_PASS="m6u6-login!"
```
_N.B. Reminder! While this is sufficient for this task, but in a production environment, these should be fetched from a secrets store._

Next, add the registry login command where appropriate:  

```sh
echo "Authenticating with container registry..."
echo "${REGISTRY_PASS}" | docker login "${REGISTRY}" -u "${REGISTRY_USER}" --password-stdin
echo
```

Now re-run the script. Your revised output should appear as follows:  

```sh
=== Starting deployment for checkout-service ===

Authenticating with container registry...
Login Succeeded

Pulling container image from local registry: localhost:5000/checkout-service:v1.0.0...
Error response from daemon: failed to resolve reference "localhost:5000/checkout-service:v1.0.0": localhost:5000/checkout-service:v1.0.0: not found
```

This is good!  
You're now successfully authenticated with the registry, but we're of course missing our image.  
We'll handle this in the next task.




# Task 4: Build and push the image

So let's get our image in place...  

First, build the image on the host machine with:  
```sh
docker build -t localhost:5000/checkout-service:v1.0.0 .
```

Inspect `docker images` to ensure you have the image present:  

```sh
IMAGE                                    ID             DISK USAGE   CONTENT SIZE   EXTRA
httpd:2.4.68                             979c38c2228d        177MB         47.6MB        
localhost:5000/checkout-service:v1.0.0   41d3fbd6125d        200MB         48.8MB        
registry:3.1.1                           1be55279f18a       84.2MB         20.4MB    U 
```

Next, push the image to your local Docker registry:  

```sh
docker push localhost:5000/checkout-service:v1.0.0
```

Your output will appear similar to:  

```sh
The push refers to repository [localhost:5000/checkout-service]
6310eb16bf42: Pushed 
d4a378e57055: Pushed 
6bd54ebeb5af: Pushed 
3d2c3ff37d4c: Pushed 
2a28bdd74d9c: Pushed 
e507e9b0be9d: Pushed 
d4f681f8486c: Pushed 
13903c2dbd92: Pushed 
v1.0.0: digest: sha256:41d3fbd6125d6f81638582613c87c0e5a4a89ef6ec5ec68ff580f6034c02e6a9 size: 856
```

Now we'll prove the push worked!  
Remove your locally built image with `docker rmi localhost:5000/checkout-service:v1.0.0`:  

```sh
Untagged: localhost:5000/checkout-service:v1.0.0
Deleted: sha256:41d3fbd6125d6f81638582613c87c0e5a4a89ef6ec5ec68ff580f6034c02e6a9
```

Verify this with `docker images`:  

```sh
IMAGE            ID             DISK USAGE   CONTENT SIZE   EXTRA
httpd:2.4.68     979c38c2228d        177MB         47.6MB        
registry:3.1.1   1be55279f18a       84.2MB         20.4MB    U 
```

Finally, let's pull the previously pushed image back to your host system:  
```sh
docker pull localhost:5000/checkout-service:v1.0.0
```

Ensure you can see it again with `docker images`.

As a final task so that we can quickly rebuild the image, add the following steps to the `build.sh` file:  

1. `docker login`
1. `docker build`
1. `docker push`




# Task 5: Diagnosing the failures (part 2)

Now you have the required image pushed to the registry, rerun the deployment script.  

This time you should see an output similar to:  
```sh
=== Starting deployment for checkout-service ===

Authenticating with container registry...
Login Succeeded

Pulling container image from local registry: localhost:5000/checkout-service:v1.0.0...
v1.0.0: Pulling from checkout-service
Digest: sha256:69a62c16643b7387cdbb54aaa0e9cc4abcdcdae7d6d133ecce24152d0f51ba2d
Status: Image is up to date for localhost:5000/checkout-service:v1.0.0
localhost:5000/checkout-service:v1.0.0

Stopping existing container: checkout-service...

Provisioning new container instance from tag v1.0.0...
0e5a94f532473570ec2715f39c408ee7ca97ab55c15acbc4414877653f43abe7

Updating running application container in-place...
Defaulting to user installation because normal site-packages is not writeable
Requirement already satisfied: flask==3.1.3 in ./usr/local/lib/python3.14/site-packages (from -r requirements.txt (line 1)) (3.1.3)
Requirement already satisfied: gunicorn==26.2.0 in ./usr/local/lib/python3.14/site-packages (from -r requirements.txt (line 2)) (26.2.0)
Requirement already satisfied: blinker>=1.9.0 in ./usr/local/lib/python3.14/site-packages (from flask==3.1.3->-r requirements.txt (line 1)) (1.9.0)
Requirement already satisfied: click>=8.1.3 in ./usr/local/lib/python3.14/site-packages (from flask==3.1.3->-r requirements.txt (line 1)) (8.5.0)
Requirement already satisfied: itsdangerous>=2.2.0 in ./usr/local/lib/python3.14/site-packages (from flask==3.1.3->-r requirements.txt (line 1)) (2.2.0)
Requirement already satisfied: jinja2>=3.1.2 in ./usr/local/lib/python3.14/site-packages (from flask==3.1.3->-r requirements.txt (line 1)) (3.1.6)
Requirement already satisfied: markupsafe>=2.1.1 in ./usr/local/lib/python3.14/site-packages (from flask==3.1.3->-r requirements.txt (line 1)) (3.0.3)
Requirement already satisfied: werkzeug>=3.1.0 in ./usr/local/lib/python3.14/site-packages (from flask==3.1.3->-r requirements.txt (line 1)) (3.1.8)
 * Serving Flask app 'app'
 * Debug mode: off
Address already in use
Port 8000 is in use by another program. Either identify and stop that program, or start the server with a different port.
```

**What issues and/or errors do you spot from this output?**  

Make a note of what you think before proceeding.




# Task 6: Fixing the issues

Hopefully you spotted the following issues from the previous output:  

1. `Defaulting to user installation because normal site-packages is not writeable` is a result of `pip` not running correctly, as it originally runs as `root` during container build but the running container is `USER nobody`, so no longer has the same permissions.
2. The larger issue is that `pip install` is being attempted in the live container.
3. Similarly, the application is being attempted to run after the supposed update via `pip` but fails with `Port 8000 is in use by another program.` as the app is already running!

Ultimately, these are **ALL** antipatterns of immutable infrastructure!  
Rather than patch an in-service container, you _must_ always **replace** it with an new build image!  

Therefore you need to apply the following changes:  

1. Remove the in-service updates.
2. Update the application version to `v1.1.0` in `app.py`, `build.sh` and `deploy.sh`.
3. Add the following health check:

```sh
echo "Executing automated health check..."
sleep 3
if curl -s -f "http://localhost:${HOST_PORT}/health" > /dev/null; then
    echo "=== Success: ${APP_NAME} deployed successfully and is healthy ==="
    exit 0
else
    echo "=== Error: Health check failed for ${APP_NAME}! Initiating pipeline failure ==="
    # In a production pipeline, an automated rollback step would execute here
    exit 1
fi
```

_N.B. The versioning performed in #2 would usually be fully handled via CI and passed into build/deployment scripts dynamically!_  

Once you've made the changes, rerun the build script which should output similar to:  
```sh
Authenticating with container registry...
Login Succeeded
Building immutable image: localhost:5000/checkout-service:v1.1.0...
[+] Building 1.3s (9/9) FINISHED                                                                                                                                         docker:default
 => [internal] load build definition from Dockerfile                                                                                                                               0.0s
 => => transferring dockerfile: 572B                                                                                                                                               0.0s
 => [internal] load metadata for docker.io/library/python:3.14-slim                                                                                                                0.7s
 => [internal] load .dockerignore                                                                                                                                                  0.0s
 => => transferring context: 2B                                                                                                                                                    0.0s
 => [1/5] FROM docker.io/library/python:3.14-slim@sha256:cad9a2c871761c413caa6fdd6441c783451e740a48aaeba60ae62a8b53525ef6                                                          0.0s
 => => resolve docker.io/library/python:3.14-slim@sha256:cad9a2c871761c413caa6fdd6441c783451e740a48aaeba60ae62a8b53525ef6                                                          0.0s
 => [internal] load build context                                                                                                                                                  0.0s
 => => transferring context: 638B                                                                                                                                                  0.0s
 => CACHED [2/5] COPY requirements.txt ./                                                                                                                                          0.0s
 => CACHED [3/5] RUN pip install --no-cache-dir -r requirements.txt                                                                                                                0.0s
 => [4/5] COPY app.py ./                                                                                                                                                           0.1s
 => exporting to image                                                                                                                                                             0.3s
 => => exporting layers                                                                                                                                                            0.1s
 => => exporting manifest sha256:7a8f104a20f578f0d2fb22c67d62d5398c41cc2458683a7db327cd890efcb19d                                                                                  0.0s
 => => exporting config sha256:134d641674a530762b18eecf9acf8319894aa4ca523fdff1081af34678fc145e                                                                                    0.0s
 => => exporting attestation manifest sha256:6d154c4920b4372b908d1a5728c0715b6ce32671f91d39b27a73fe99f626df2b                                                                      0.0s
 => => exporting manifest list sha256:ad2d869829724c5029fd101d6e62c31584d46410168081d168968791ecc6455f                                                                             0.0s
 => => naming to localhost:5000/checkout-service:v1.1.0                                                                                                                            0.0s
 => => unpacking to localhost:5000/checkout-service:v1.1.0                                                                                                                         0.0s
Pushing immutable image: localhost:5000/checkout-service:v1.1.0...
The push refers to repository [localhost:5000/checkout-service]
6310eb16bf42: Layer already exists 
d4a378e57055: Layer already exists 
6bd54ebeb5af: Layer already exists 
3d2c3ff37d4c: Layer already exists 
2a28bdd74d9c: Layer already exists 
e507e9b0be9d: Layer already exists 
388225d89e94: Pushed 
da76fef71811: Pushed 
v1.1.0: digest: sha256:ad2d869829724c5029fd101d6e62c31584d46410168081d168968791ecc6455f size: 856
```

Verify you can see the new immutable image with `docker images`:  

```sh
IMAGE                                    ID             DISK USAGE   CONTENT SIZE   EXTRA
httpd:2.4.68                             979c38c2228d        177MB         47.6MB        
localhost:5000/checkout-service:v1.0.0   69a62c16643b        200MB         48.8MB    U   
localhost:5000/checkout-service:v1.1.0   ad2d86982972        200MB         48.8MB        
registry:3.1.1                           1be55279f18a       84.2MB         20.4MB    U
```

And to thoroughly test your deployment script, remove the "local" image with `docker rmi localhost:5000/checkout-service:v1.1.0`.  

Run `docker ps` to view the currently running deployment:  

```sh
CONTAINER ID   IMAGE                                    COMMAND                  CREATED             STATUS             PORTS                                               NAMES
a501f96b466f   localhost:5000/checkout-service:v1.0.0   "gunicorn --bind 0.0…"   14 minutes ago      Up 14 minutes      0.0.0.0:80->8000/tcp, [::]:80->8000/tcp   checkout-service
79f394d16f23   registry:3.1.1                           "/entrypoint.sh /etc…"   About an hour ago   Up About an hour   0.0.0.0:5000->5000/tcp, [::]:5000->5000/tcp         local-registry

```

Finally, rerun your amended deployment, which should output similar to:  

```sh
=== Starting automated deployment for checkout-service ===

Authenticating with container registry...
Login Succeeded

Pulling immutable image: localhost:5000/checkout-service:v1.1.0...
v1.1.0: Pulling from checkout-service
da76fef71811: Pull complete 
388225d89e94: Download complete 
Digest: sha256:ad2d869829724c5029fd101d6e62c31584d46410168081d168968791ecc6455f
Status: Downloaded newer image for localhost:5000/checkout-service:v1.1.0
localhost:5000/checkout-service:v1.1.0

Stopping existing container: checkout-service...
checkout-service

Removing old container instance: checkout-service...
checkout-service

Provisioning new container instance from tag v1.1.0...
e6e95fda20ec2a688af703e4c2c57318ced21c5f19ba953e194a19ba1ef7c41e

Executing automated health check...
=== Success: checkout-service deployed successfully and is healthy ===
```

Check `docker ps` once again to verify you're now running the updated version:  

```sh
CONTAINER ID   IMAGE                                    COMMAND                  CREATED             STATUS             PORTS                                         NAMES
e6e95fda20ec   localhost:5000/checkout-service:v1.1.0   "gunicorn --bind 0.0…"   32 seconds ago      Up 32 seconds      0.0.0.0:80->8000/tcp, [::]:80->8000/tcp       checkout-service
79f394d16f23   registry:3.1.1                           "/entrypoint.sh /etc…"   About an hour ago   Up About an hour   0.0.0.0:5000->5000/tcp, [::]:5000->5000/tcp   local-registry
```
