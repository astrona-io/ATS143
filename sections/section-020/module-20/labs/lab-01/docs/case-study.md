---
learning_objectives:
- Read the exposed ports and the stop signal of an image with podman image inspect
- Read the labels and the digest of an image on a registry with skopeo inspect, without pulling it
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode, Podman 6.1.3 and skopeo installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in the container store of `student`. A registry runs on `localhost:5000` as a root container, speaks plain HTTP and holds `localhost:5000/tools/probe-143:2.1`. That image is in no container store of the machine. The directory `~/answers-143` does not exist yet.
