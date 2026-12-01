# Docker Habits In Podman

Podman uses the same command names and options as the Docker command line for everyday work. `docker run -d -p 8080:80 nginx` becomes `podman run -d -p 8080:80 nginx`, and the same is true for `ps`, `logs`, `exec`, `stop`, `rm`, `images`, `pull`, `push`, `build` and many more. Images are the same too: Podman runs the images from Docker Hub without any change.

## Let docker run Podman

If your fingers type `docker` out of habit, or a script calls `docker`, you can make that name run Podman. The simplest way is a shell alias:

```sh
alias docker=podman
docker ps
```

```text
CONTAINER ID  IMAGE       COMMAND     CREATED     STATUS      PORTS       NAMES
```

`docker ps` now prints the table of `podman ps`. An alias typed at the prompt lasts only for the current shell. To keep it, add the line to `~/.bashrc`, which bash reads for every new interactive shell:

```sh
echo 'alias docker=podman' >> ~/.bashrc
source ~/.bashrc
type docker
```

```text
docker is aliased to `podman'
```

An alias works only in interactive shells, not in scripts. For scripts, Fedora has the package `podman-docker`. It installs a `/usr/bin/docker` program that calls Podman, so every user and every script gets the `docker` command. It needs `sudo dnf install podman-docker`; the playground does not have it.

## What changes when you switch

The commands stay, but a few things work differently, and they explain most surprises:

- **No daemon.** There is no background service to start before you work. `podman` starts containers itself, and each container has its own small monitor process, conmon.
- **Rootless by default.** As a normal user, your containers, images and volumes live in your own store under `~/.local/share/containers`. `sudo podman` uses a different store, so containers started with `sudo` do not show up in your `podman ps`.
- **Ports below 1024.** A rootless container cannot publish host port 80 or 443. Use a port such as 8080.
- **Short names.** Docker always adds `docker.io` to a short name. Podman resolves short names with aliases and search registries, and may ask you to choose. Fully qualified names behave the same in both tools.
- **Pods.** Podman can group containers into pods, which share a network, like a Kubernetes pod. Docker has no pods.

## Common pitfalls

> [!WARNING]
> - An alias does not work in scripts or in `sudo docker`. Use `podman` there, or the `podman-docker` package.
> - Containers started with `sudo podman` live in root's store. Run `podman ps` without `sudo` for your own containers.
> - A Docker command that uses a short name can resolve to another registry in Podman. Write the full name.
