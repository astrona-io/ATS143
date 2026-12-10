---
learning_objectives:
- Save several images into one archive file with podman save
- Load an image archive with podman load
- Build and push a manifest list with podman manifest
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `docker.io/library/busybox:1.37.0` and `quay.io/podman/hello:latest` are in the container store of `student`. The archive file `~/incoming-143/tool-143.tar` holds one image named `localhost/tool-143:2.0`, which is not in the store yet. A registry runs on `localhost:5000` as a root container, and the drop-in file `/etc/containers/registries.conf.d/50-lab-registry.conf` marks it as reachable over plain HTTP. The registry needs no login. It holds the busybox 1.37.0 image for `linux/amd64` as `base/busybox-143:amd64` and the one for `linux/arm64` as `base/busybox-143:arm64`. The machine itself has an `amd64` processor.
