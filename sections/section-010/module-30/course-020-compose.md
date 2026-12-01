# Compose Files With Podman

Many projects describe their containers in a Compose file, `compose.yaml`: which services to run, from which images, with which ports. Docker runs the file with `docker compose`. Podman has the command `podman compose`, which hands the file to a Compose program, a **compose provider**.

## How podman compose works

`podman compose` does not read Compose files itself. It looks for a provider and runs it. The two providers are `docker-compose`, the program of the Docker project, and `podman-compose`, a separate program written for Podman. Fedora packages `podman-compose`, and your playground has it installed. Each run starts with a note that names the provider:

```sh
podman compose version
```

```text
>>>> Executing external compose provider "/opt/homebrew/bin/podman-compose". Please see podman-compose(1) for how to disable this message. <<<<

podman version 6.2.1
podman-compose version 1.6.0
```

This output comes from a Mac. On your playground the provider is `/usr/bin/podman-compose`, and the versions are those of the Fedora 45 packages. When both providers are installed, Podman uses the first one it finds in the list `compose_providers` of `containers.conf`.

## A Compose file

Create a project folder with a file `compose.yaml`. This file describes a web server and a cache:

```sh
mkdir -p ~/shop
cd ~/shop
cat > compose.yaml <<'YAML'
services:
  web:
    image: docker.io/library/nginx:1.30.8-alpine
    ports:
      - "8080:80"
  cache:
    image: docker.io/valkey/valkey:9.2.1-alpine
YAML
```

Each entry under `services` becomes one container. The project gets the name of its folder, here `shop`, unless you pass `-p <name>`.

## Start, list and stop

`up -d` creates and starts every service in the background:

```sh
podman compose up -d
```

`podman-compose` prints the IDs of what it creates and then the container names, `shop_web_1` and `shop_cache_1`. It creates a network `shop_default` for the project, so the services reach each other by service name: the web container can connect to the host name `cache`. It also puts the containers into a pod named `pod_shop`.

`ps` lists the containers of the project:

```sh
podman compose ps
```

```text
CONTAINER ID  IMAGE                                  COMMAND               CREATED        STATUS        PORTS                 NAMES
d153c937658a  docker.io/library/nginx:1.30.8-alpine  nginx -g daemon o...  2 seconds ago  Up 3 seconds  0.0.0.0:8080->80/tcp  shop_web_1
d74891022b2d  docker.io/valkey/valkey:9.2.1-alpine   valkey-server         2 seconds ago  Up 2 seconds  6379/tcp              shop_cache_1
```

The provider note is left out here. The containers are ordinary Podman containers, so `podman ps` lists them too. Compose marks each one with labels, which `podman inspect` shows:

```sh
podman inspect --format '{{index .Config.Labels "com.docker.compose.project"}} {{index .Config.Labels "com.docker.compose.service"}}' shop_web_1
```

```text
shop web
```

`podman compose logs cache` prints the output of one service, with the service name in front of each line. `podman compose down` stops and removes the containers, the pod and the network of the project, but keeps the images.

![Diagram: podman compose hands compose.yaml to podman-compose, which creates the containers shop_web_1 and shop_cache_1 in the network shop_default](images/compose-flow.svg)

The drawing shows that Podman itself runs the containers in the end; the provider only reads the file and calls Podman.

## Common pitfalls

> [!WARNING]
> - Run `podman compose` in the folder that holds `compose.yaml`, or pass the file with `-f`.
> - A port below 1024 in `ports:` fails for a rootless user. Change it to 1024 or higher.
> - `podman compose down` removes the containers. Data that is not in a volume is lost.
> - A short image name in `compose.yaml` can fail without a terminal. Use fully qualified names.
