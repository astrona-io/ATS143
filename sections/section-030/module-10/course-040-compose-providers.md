# Choose A Compose Provider

`podman compose` does not read a Compose file itself. It starts a separate program, the compose provider, and that program does the work. Two providers exist, `podman-compose` and `docker-compose`, and they reach Podman in two different ways. When a Compose project behaves differently on two machines, the provider is often the reason, so it pays to know which one runs and how to choose it.

## How Podman picks the provider

Podman looks for a provider in a fixed order. First it reads the environment variable `PODMAN_COMPOSE_PROVIDER`. When that variable is set, Podman runs the program it names. When it is not set, Podman reads the list `compose_providers` in the `[engine]` table of `containers.conf`, the main Podman configuration file. It searches your `PATH` for each entry in turn, and the first program it finds wins. The built-in list holds `docker-compose` first and `podman-compose` second, so `docker-compose` runs whenever it is installed.

You can see the choice in the note that every run prints. Ask for `podman-compose` by name:

```sh
PODMAN_COMPOSE_PROVIDER=podman-compose podman compose version
```

```text
>>>> Executing external compose provider "podman-compose". Please see podman-compose(1) for how to disable this message. <<<<

podman version 6.2.1
podman-compose version 1.6.0
```

This output comes from a Mac; your playground prints the versions of its Fedora 45 packages. When the named program is missing, Podman stops with an error such as `exec: "docker-compose": executable file not found in $PATH`. Your playground has only `podman-compose` installed, so that is the provider it always uses.

## Make the choice permanent

A variable lasts only for one shell. To choose a provider for good, write it into your own configuration file. Podman reads `~/.config/containers/containers.conf` for your user, and a setting there wins over the same setting in the system files in `/etc/containers` and `/usr/share/containers`.

Save this as `~/.config/containers/containers.conf`:

```toml
[engine]
compose_providers = ["podman-compose"]
compose_warning_logs = false
```

`compose_providers` now holds one entry, so Podman never looks for `docker-compose`. `compose_warning_logs = false` turns off the note about the external provider. Then check the result:

```sh
podman compose version
```

```text
podman version 6.2.1
podman-compose version 1.6.0
```

The note is gone, and the versions on your playground again differ from this Mac output. For one shell only, `PODMAN_COMPOSE_WARNING_LOGS=false` turns off the note in the same way.

## Two ways to reach Podman

The two providers read the same Compose file, but they talk to Podman in different ways. `podman-compose` runs `podman` commands, for example `podman run` and `podman network create`, one for each object in the file. It needs no socket. By default it also puts the containers of a project into a pod named `pod_<project>` and names them `<project>_<service>_1`.

`docker-compose` was written for the Docker engine. It never runs a command; it sends requests to the Docker API. Before Podman starts it, Podman sets the variable `DOCKER_HOST` to the address of your own Podman API socket, `unix://$XDG_RUNTIME_DIR/podman/podman.sock`, unless `DOCKER_HOST` is set already. It also sets `DOCKER_BUILDKIT=0`, because Podman does not offer the BuildKit build service. The Podman API service behind the socket then creates the containers in your rootless store. So `docker-compose` works only when the socket answers:

```sh
systemctl --user enable --now podman.socket
```

```mermaid
flowchart LR
    U["podman compose up -d"] -->|"provider: podman-compose"| PC["podman-compose"]
    U -->|"provider: docker-compose"| DC["docker-compose"]
    PC -->|"podman run ..."| S["rootless store"]
    DC -->|"API over DOCKER_HOST"| SOCK["podman.sock"]
    SOCK -->|"podman system service"| S
```

The drawing shows that both paths end in the same rootless store; only `docker-compose` needs the API socket in between.

`docker-compose` creates no pod, and it names containers `<project>-<service>-1`, with hyphens. A script that looks for `shop_web_1` therefore finds nothing when the other provider ran the project. The labels `com.docker.compose.project` and `com.docker.compose.service` are set by both providers, so a filter such as `podman ps --filter label=com.docker.compose.project=shop` works with either one.

You now know which provider runs, how to fix the choice in `containers.conf`, and why `docker-compose` needs `podman.socket` while `podman-compose` does not. What stays open is the data: the containers of a project lose their files when `podman compose down` removes them, unless the Compose file keeps the data in a volume.

## Common pitfalls

> [!WARNING]
> - `docker-compose` fails with an error about connecting to the Docker daemon when `podman.socket` is not running. Run `systemctl --user enable --now podman.socket` first.
> - A `DOCKER_HOST` left over in your shell wins over the address that Podman would set. Check it with `echo $DOCKER_HOST`.
> - Container names differ between the providers. Find the containers of a project with the label `com.docker.compose.project`, not by name.
> - `compose_providers` and `compose_warning_logs` belong in the `[engine]` table. Put them under the `[engine]` line, or Podman does not apply them.
