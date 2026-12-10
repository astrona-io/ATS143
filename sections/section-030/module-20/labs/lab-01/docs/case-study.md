---
learning_objectives:
- Read disk use per object type with podman system df
- Remove stopped containers and dangling images with the prune commands
- Remove one unused image by name without pruning named images
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The container `svc-143` runs from `docker.io/library/nginx:1.30.8-alpine`. The containers `scratch-143-1` and `scratch-143-2` ran from busybox and have exited. The image `localhost/app-143:latest` was built three times from `~/build-143/Containerfile`, so the two earlier builds are left as images without a name. The tag `localhost/keep-143:1.0` points at the busybox image, and `docker.io/valkey/valkey:9.2.1-alpine` is stored but no container uses it.

## Why it matters

A build machine fills its disk with stopped containers and old builds. The team wants the space back without stopping the service on the machine and without losing the images they keep on purpose. A prune with `-a` or a reset would free the most space and would also remove those images.
