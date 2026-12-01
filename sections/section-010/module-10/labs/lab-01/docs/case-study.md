---
learning_objectives:
- Run a container in the background with a name and a published port
- Run a command inside a container and inspect its settings
- Remove a stopped container
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in the container store of `student`. The container `old-143` was created from busybox and has exited. No container named `web-143` exists yet.
