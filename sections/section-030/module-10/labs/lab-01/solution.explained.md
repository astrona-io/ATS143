---
title: Why it works
order: 20
summary: How podman compose names the project, why the socket must be enabled in the user session, and where bash reads aliases from.
---
# Run A Compose Project And The Docker API With Podman — Why It Works

This page explains what each step changes and what the checks look at.

## The Compose project

`podman compose` hands `compose.yaml` to the provider `podman-compose`. The provider names the project after the folder that holds the file, so running it in `~/shop-143` gives the project `shop-143`; `-p shop-143` from another folder does the same. It creates a network for the project and one container per service, and labels each container with `com.docker.compose.project` and `com.docker.compose.service`.

The check lists your containers with the project label, requires both services to be running, and fetches the page on port 8143, which the file publishes for `web`.

## The socket in the user session

`podman.socket` is a systemd unit that holds the socket file and starts `podman system service` when a client connects. `systemctl --user` manages the units of your own session, so the socket is created at `/run/user/<uid>/podman/podman.sock` and serves your rootless store. `enable` makes systemd start it at every login, which covers "after every restart", and `--now` starts it at once. With `sudo systemctl`, you would turn on the root socket at `/run/podman/podman.sock` instead.

The check asks systemd whether the unit is enabled and active for `student`, and sends `GET /_ping` through the socket file.

## The alias

bash reads `~/.bashrc` when it starts an interactive shell, so an alias there exists in every new terminal. `source ~/.bashrc` loads it into the shell you already have. The check reads `~/.bashrc` and looks for the line `alias docker=podman`, with or without quotes around `podman`.
