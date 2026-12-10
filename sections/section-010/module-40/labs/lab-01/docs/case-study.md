---
learning_objectives:
- Give a container a restart policy and keep it running after a boot
- Limit the memory and processor time of a container
- Change the memory limit of a running container
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode and Podman 6.1.3 installed. You are logged in as `student`, a normal user with lingering turned on. The images `docker.io/library/nginx:1.30.8-alpine`, `docker.io/library/busybox:1.37.0` and `docker.io/valkey/valkey:9.2.1-alpine` are in the container store of `student`. The container `probe-143` runs `sleep` from busybox and has no memory or CPU limit. The user unit `podman-restart.service` is disabled, and no container named `beacon-143` or `cargo-143` exists yet.
