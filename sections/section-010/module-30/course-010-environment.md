# Environment Variables

Many programs read their settings from environment variables instead of from a configuration file. A database reads its password from one, and a web application reads the address of its database from another. Containers use the same idea: you start one image many times and give each container its own settings at start time. This part shows where the variables of a container come from and how to set them.

## The variables a container starts with

Start with a container that sets nothing. The `env` program inside busybox prints every variable it receives:

```sh
podman run --rm docker.io/library/busybox:1.37.0 env
```

```text
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
container=podman
HOME=/root
HOSTNAME=0b49cfa548a6
```

The four variables come from two places. `PATH` comes from the image: its configuration stores a list of variables that every container gets. Podman adds `container=podman`, so a program can tell it runs in a Podman container, and it sets `HOME` and `HOSTNAME`. The host name on your machine differs, because it is the short ID of the container.

You can read the list that an image stores without starting a container. `podman image inspect` prints the image configuration, and `--format` picks the field `.Config.Env`:

```sh
podman image inspect --format '{{.Config.Env}}' docker.io/library/nginx:1.30.8-alpine
```

```text
[PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin NGINX_VERSION=1.30.8 PKG_RELEASE=1 DYNPKG_RELEASE=1 NJS_VERSION=1.0.2 NJS_RELEASE=1 ACME_VERSION=0.4.2]
```

The nginx image stores its version numbers as variables. Every nginx container starts with them.

## Set a variable with -e

The option `-e NAME=value` (long form `--env`) adds a variable or replaces one from the image. You can give `-e` as often as you need:

```sh
podman run --rm -e CARGO_MODE=bulk -e PATH=/bin docker.io/library/busybox:1.37.0 env
```

The output now holds `CARGO_MODE=bulk`, and `PATH` is `/bin` instead of the value from the image. With `-e NAME` and no `=value`, Podman takes the value from the shell that runs `podman`. If your shell has no such variable, the container does not get it either:

```sh
export DECK=seven
podman run --rm -e DECK docker.io/library/busybox:1.37.0 printenv DECK
```

```text
seven
```

## Read many variables from a file

A long list of `-e` options is hard to read and easy to get wrong. `--env-file` reads the variables from a file instead, one `NAME=value` per line. Create a folder for it with `mkdir -p ~/cargo`, then save this as `~/cargo/app.env`:

```text
# settings for the cargo container
CARGO_MODE=bulk
CARGO_LIMIT=40
GREETING=hello world
```

Start a container that keeps running, with the file and one more `-e` option:

```sh
podman run -d --name cargo --env-file ~/cargo/app.env -e CARGO_LIMIT=80 docker.io/library/busybox:1.37.0 sleep 3600
```

Then check the result:

```sh
podman exec cargo printenv CARGO_MODE CARGO_LIMIT GREETING
```

```text
bulk
80
hello world
```

Podman reads the file line by line. An empty line or a line that starts with `#` is skipped. Everything after the first `=` is the value, used exactly as written: spaces stay, and quotes are not removed, so `GREETING="hello world"` would give a value that starts with a quote character. Podman does not expand variables such as `$HOME` inside the file.

## Which value wins

The same name can come from several places. Podman applies them in a fixed order, and a later step replaces an earlier one: first the image, then the env files (in the order you give them), then the `-e` options. That is why `CARGO_LIMIT` is `80` above: `-e` beats the file, even though the file sets `40`. The order of the options on the command line does not change this.

![Diagram: the variables of the image are replaced by the env file, and the env file values are replaced by -e options, giving the final environment of the container](images/env-precedence.svg)

The drawing shows the three layers and which one wins for `CARGO_LIMIT`.

The final list is saved in the container configuration. `podman inspect` reads it, also while the container is stopped:

```sh
podman inspect --format '{{.Config.Env}}' cargo
```

```text
[CARGO_LIMIT=80 GREETING=hello world PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin container=podman CARGO_MODE=bulk HOME=/root HOSTNAME=a23590684684]
```

The order of the variables in this list can differ on your machine; the values are the same. The variables of a container are fixed when Podman creates it. `podman exec -e NAME=value` sets a variable for that one extra program only; the main program keeps its own list. To change a setting for good, remove the container and run a new one. You now know where every variable comes from; what remains open is which program the container starts with them.

## Common pitfalls

> [!WARNING]
> - Options such as `-e` and `--env-file` go before the image name. After the image name they become arguments of the program.
> - Quotes in an env file are kept as part of the value. Write `GREETING=hello world`, not `GREETING="hello world"`.
> - `-e NAME` without a value sets nothing when your shell has no variable `NAME`.
> - `podman inspect` shows every value in plain text. Do not pass passwords this way on a shared machine.
