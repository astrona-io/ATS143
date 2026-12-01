---
learning_objectives:
- Use Docker habits, Compose files and the Docker API with Podman
---
# Playground Guide: Coming From Docker

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. Podman and `podman-compose` are installed, and the images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/valkey/valkey:9.2.1-alpine` are in your store. Keep this shell open while you work through the pages of the module.

## Type docker, run Podman

```sh
alias docker=podman
docker ps
type docker
```

## Run a Compose project

```sh
mkdir -p ~/shop && cd ~/shop
cat > compose.yaml <<'YAML'
services:
  web:
    image: docker.io/library/nginx:1.30.8-alpine
    ports:
      - "8080:80"
  cache:
    image: docker.io/valkey/valkey:9.2.1-alpine
YAML
podman compose up -d
podman compose ps
curl -s http://localhost:8080 | grep title
podman compose logs cache
podman compose down
```

## Turn on the API socket

```sh
systemctl --user enable --now podman.socket
systemctl --user cat podman.socket
curl -s --unix-socket "$XDG_RUNTIME_DIR/podman/podman.sock" http://d/_ping
curl -s --unix-socket "$XDG_RUNTIME_DIR/podman/podman.sock" http://d/version
export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock"
```

## Common pitfalls

> [!WARNING]
> - An alias does not work in scripts.
> - Run `podman compose` in the folder of `compose.yaml`.
> - `systemctl --user` without `sudo` manages your own socket.
