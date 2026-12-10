# Summary

Podman uses the same command names and options as the Docker command line for everyday work, and it runs the same images. `alias docker=podman` in `~/.bashrc` lets you keep typing `docker` in interactive shells; the package `podman-docker` adds a `/usr/bin/docker` program for scripts. The main differences are no daemon, a rootless store per user, no host ports below 1024 for rootless containers, careful short-name resolution and pods.

`podman compose` runs a Compose file through a compose provider, `podman-compose` or `docker-compose`. `up -d` starts every service, `ps` lists the containers, `logs` prints their output and `down` removes them with their network. With `podman-compose`, containers are named `<project>_<service>_1`, share the network `<project>_default` and carry the label `com.docker.compose.project`.

Podman picks the provider from `PODMAN_COMPOSE_PROVIDER`, then from the list `compose_providers` in the `[engine]` table of `containers.conf`; the first program found wins, and the built-in list puts `docker-compose` first. `podman-compose` runs `podman` commands and needs no socket. `docker-compose` sends Docker API requests to the address in `DOCKER_HOST`, which Podman sets to your own API socket, so it needs `podman.socket`. It creates no pod and names containers `<project>-<service>-1`.

The unit `podman.socket` gives Podman a Docker-compatible API. `systemctl --user enable --now podman.socket` turns it on for your user at `$XDG_RUNTIME_DIR/podman/podman.sock`; systemd starts `podman system service` only when a tool connects. `DOCKER_HOST=unix://$XDG_RUNTIME_DIR/podman/podman.sock` points Docker tools at it, and `/_ping` answers `OK`.

Key facts to remember:

- An alias works only in interactive shells.
- `podman compose` needs a provider program installed.
- Use `systemctl --user` without `sudo` for your own socket.
- The root socket `/run/podman/podman.sock` serves root's store.

<!-- astrona:playground:destroy -->
