---
learning_objectives:
- Print only the log lines you need with podman logs
- Run a command inside a container as another user with podman exec
- Copy files between the host and a container with podman cp
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in the container store of `student`. The container `beacon-143` runs nginx and publishes host port 8243 to container port 80. The container `probe-143` runs busybox: it wrote five lines to its log, two of them with `ERROR`, and now sleeps. The file `~/beacon-143/status.html` holds a short web page. The folder `~/probe-143` does not exist yet.
