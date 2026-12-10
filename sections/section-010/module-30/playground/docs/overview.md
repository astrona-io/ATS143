---
learning_objectives:
- Set environment variables with -e and --env-file and read them back
- Read and replace the entrypoint and the command of an image
---
# Playground Guide: Environment, Entrypoint And Command

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. Podman is installed, and the images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in your store. Keep this shell open while you work through the pages of the module.

## Environment variables

Look at the variables a container gets without any option, then add two of your own:

```sh
podman run --rm docker.io/library/busybox:1.37.0 env
podman image inspect --format '{{.Config.Env}}' docker.io/library/nginx:1.30.8-alpine
podman run --rm -e CARGO_MODE=bulk -e PATH=/bin docker.io/library/busybox:1.37.0 env
export DECK=seven
podman run --rm -e DECK docker.io/library/busybox:1.37.0 printenv DECK
```

## An env file

Create the folder `~/cargo` with `mkdir -p ~/cargo`. Save this as `~/cargo/app.env`:

```text
# settings for the cargo container
CARGO_MODE=bulk
CARGO_LIMIT=40
GREETING=hello world
```

Start it:

```sh
podman run -d --name cargo --env-file ~/cargo/app.env -e CARGO_LIMIT=80 docker.io/library/busybox:1.37.0 sleep 3600
```

Then check the result:

```sh
podman exec cargo printenv CARGO_MODE CARGO_LIMIT GREETING
podman inspect --format '{{.Config.Env}}' cargo
podman rm -f cargo
```

`CARGO_LIMIT` is `80`, because `-e` comes after the env file.

## Entrypoint and command

Read the start command of both images, replace the command, then replace the entrypoint:

```sh
podman image inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}}' docker.io/library/nginx:1.30.8-alpine
podman image inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}}' docker.io/library/busybox:1.37.0
podman run --rm docker.io/library/nginx:1.30.8-alpine nginx -v
podman run --rm --entrypoint nginx docker.io/library/nginx:1.30.8-alpine -v
podman run --rm --entrypoint /bin/sh docker.io/library/busybox:1.37.0 -c 'echo cargo bay $((6*7))'
```

## Quiet logs and a one-shot container

```sh
podman run -d --name beacon -p 8080:80 -e NGINX_ENTRYPOINT_QUIET_LOGS=1 docker.io/library/nginx:1.30.8-alpine
podman logs beacon
podman run -d --name probe --entrypoint /bin/echo docker.io/library/busybox:1.37.0 probe ready
podman logs probe
podman inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}} {{.State.ExitCode}}' probe
podman rm -f beacon probe
```

## Common pitfalls

> [!WARNING]
> - Options such as `-e`, `--env-file` and `--entrypoint` go before the image name.
> - Quotes in an env file stay part of the value.
> - `--entrypoint` clears the command of the image, so give the arguments after the image name.
