# Run And List Containers

`podman run` is the command you use most. It creates a container from an image and starts it. The options you give decide how the container runs: in the background or in your terminal, with which name, and which ports it can be reached on.

## Run a container in the background

A web server should keep running after the command returns. The option `-d` (detach) starts the container in the background:

```sh
podman run -d --name web -p 8080:80 docker.io/library/nginx:1.30.8-alpine
```

```text
9baccc1cc078...
```

The output is shortened. Podman prints the full ID of the new container, 64 hexadecimal characters, and returns at once. The ID on your machine differs. The other options:

- `--name web` gives the container a name. You use the name instead of the long ID in every later command. Without `--name`, Podman picks a random name such as `quirky_turing`.
- `-p 8080:80` publishes a port: connections to port 8080 on the host go to port 80 inside the container, where nginx listens. The host port comes first.

Check that the web server answers on the host port:

```sh
curl -s http://localhost:8080 | grep title
```

```text
<title>Welcome to nginx!</title>
```

A rootless container cannot publish a host port below 1024, because those ports need root rights. Use a port such as 8080 instead of 80.

## List containers

`podman ps` lists the running containers:

```sh
podman ps
```

```text
CONTAINER ID  IMAGE                                  COMMAND               CREATED        STATUS        PORTS                 NAMES
9baccc1cc078  docker.io/library/nginx:1.30.8-alpine  nginx -g daemon o...  2 seconds ago  Up 2 seconds  0.0.0.0:8080->80/tcp  web
```

Each line shows the short ID, the image, the command, the age, the status, the published ports and the name. `podman ps` shows running containers only. Add `-a` (all) to list stopped containers too. When you need only some columns, `--format` prints the fields you name:

```sh
podman ps -a --format '{{.Names}} {{.Status}}'
```

```text
web Up 2 minutes
```

## Run a command in the foreground

Some containers do one job and end. Without `-d`, `podman run` keeps your terminal attached to the container and returns when the program ends:

```sh
podman run --rm docker.io/library/busybox:1.37.0 echo hello from busybox
```

```text
hello from busybox
```

The words after the image name replace the default command of the image. `--rm` removes the container as soon as it ends, so it does not stay behind in `podman ps -a`.

For a shell inside a container, add `-i` (keep standard input open) and `-t` (give the container a terminal), usually written together as `-it`:

```sh
podman run --rm -it docker.io/library/busybox:1.37.0 sh
```

You get a `/ #` prompt inside the container. Run `ls /` or `ps` there, then type `exit`. The shell ends, so the container ends, and `--rm` removes it.

![Diagram: podman run -d returns at once while the container keeps running; podman run -it attaches your terminal until the program ends](images/run-modes.svg)

The drawing shows the difference: with `-d` your terminal is free at once, with `-it` it belongs to the container until the program ends.

## Common pitfalls

> [!WARNING]
> - The order is `podman run [options] image [command]`. Options after the image name are passed to the program in the container, not to Podman.
> - A second `podman run --name web` fails while a container named `web` exists, even a stopped one. Remove the old one or pick another name.
> - `-p 80:80` fails for a rootless user. Use a host port of 1024 or higher.
> - Without `-t`, a shell inside the container shows no prompt. Without `-i`, it cannot read what you type.
