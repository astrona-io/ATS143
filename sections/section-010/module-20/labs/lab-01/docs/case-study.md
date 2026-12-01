---
learning_objectives:
- Give an image a new name with podman tag
- Push an image to a registry
- Remove an image name with podman rmi
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `quay.io/podman/hello:latest` and `docker.io/library/busybox:1.37.0` are in the container store of `student`. An empty registry runs on `localhost:5000` as a root container, and the drop-in file `/etc/containers/registries.conf.d/50-lab-registry.conf` marks it as reachable over plain HTTP. The registry needs no login.
