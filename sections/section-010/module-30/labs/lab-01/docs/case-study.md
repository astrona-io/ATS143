---
learning_objectives:
- Run a Compose file with podman compose
- Turn on the Docker-compatible API socket
- Let the docker command run Podman
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode, Podman 6.1.3 and `podman-compose` installed. Docker is not installed. You are logged in as `student`, a normal user with a lingering systemd user session. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/valkey/valkey:9.2.1-alpine` are in the container store of `student`. The file `~/shop-143/compose.yaml` describes the services `web` (nginx, host port 8143) and `cache` (valkey). No container is running, and the user unit `podman.socket` is turned off.
