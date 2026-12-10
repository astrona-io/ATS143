# Entrypoint And Command

When you run `podman run docker.io/library/nginx:1.30.8-alpine` without anything after the image name, a web server starts. When you run busybox the same way, a shell starts. The image decides this, and you can change it at start time. This part shows the two fields that hold the start command of an image and how `podman run` replaces each one.

## Two fields: entrypoint and command

The configuration of an image holds two fields for the start command. The entrypoint (`Entrypoint`) is the program that always runs first. The command (`Cmd`) is a list of default arguments. Podman joins them: it runs the entrypoint and passes the command to it as arguments. When an image has no entrypoint, the first word of the command is the program.

`podman image inspect` shows both fields. Look at nginx first:

```sh
podman image inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}}' docker.io/library/nginx:1.30.8-alpine
```

```text
[/docker-entrypoint.sh] [nginx -g daemon off;]
```

So an nginx container runs `/docker-entrypoint.sh nginx -g "daemon off;"`. The entrypoint is a shell script. It runs some setup scripts and then starts the program it received as arguments, here `nginx` in the foreground. Now look at busybox:

```sh
podman image inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}}' docker.io/library/busybox:1.37.0
```

```text
[] [sh]
```

Busybox has no entrypoint, and its command is `sh`, so a busybox container starts a shell.

![Diagram: podman run joins the entrypoint and the command of the image; words after the image name replace the command, and --entrypoint replaces the entrypoint and clears the command](images/entrypoint-and-command.svg)

The drawing shows which field each part of a `podman run` line replaces.

Both fields are lists of strings. An image author writes them in a Containerfile, either as a JSON list such as `["nginx", "-g", "daemon off;"]` (the exec form) or as one line of text (the shell form). With the shell form, the stored list starts with `/bin/sh -c`, so a shell runs the line. When you read `[/bin/sh -c ...]` in the output of `podman image inspect`, the image uses the shell form.

## Replace the command

Every word after the image name replaces the command of the image. The entrypoint stays. With busybox, which has no entrypoint, the words become the whole start command:

```sh
podman run --rm docker.io/library/busybox:1.37.0 echo hello
```

With nginx, the words go to `/docker-entrypoint.sh` as its arguments. The script runs its setup steps only when its first argument is `nginx` or `nginx-debug`. Any other program starts at once:

```sh
podman run --rm docker.io/library/nginx:1.30.8-alpine nginx -v
```

```text
/docker-entrypoint.sh: /docker-entrypoint.d/ is not empty, will attempt to perform configuration
/docker-entrypoint.sh: Looking for shell scripts in /docker-entrypoint.d/
/docker-entrypoint.sh: Launching /docker-entrypoint.d/10-listen-on-ipv6-by-default.sh
10-listen-on-ipv6-by-default.sh: info: Getting the checksum of /etc/nginx/conf.d/default.conf
10-listen-on-ipv6-by-default.sh: info: Enabled listen on IPv6 in /etc/nginx/conf.d/default.conf
/docker-entrypoint.sh: Sourcing /docker-entrypoint.d/15-local-resolvers.envsh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/20-envsubst-on-templates.sh
/docker-entrypoint.sh: Launching /docker-entrypoint.d/30-tune-worker-processes.sh
/docker-entrypoint.sh: Configuration complete; ready for start up
nginx version: nginx/1.30.8
```

The lines that start with `/docker-entrypoint.sh:` come from the entrypoint script, not from nginx. The script prints them unless the environment variable `NGINX_ENTRYPOINT_QUIET_LOGS` has a value. That is a common pattern: an entrypoint script reads environment variables to decide what to do. Run `podman run -d --name beacon -e NGINX_ENTRYPOINT_QUIET_LOGS=1 docker.io/library/nginx:1.30.8-alpine` and `podman logs beacon` shows only the lines from nginx itself.

## Replace the entrypoint

Changing the command is not always enough, because the entrypoint still runs first. The option `--entrypoint` replaces the entrypoint of the image. It also clears the command of the image, so the words after the image name are the only arguments:

```sh
podman run --rm --entrypoint nginx docker.io/library/nginx:1.30.8-alpine -v
```

```text
nginx version: nginx/1.30.8
```

This time `/docker-entrypoint.sh` did not run, so its lines are gone. The same option turns busybox into a one-shot task. Here `/bin/sh` is the entrypoint and `-c` with a script is the command:

```sh
podman run --rm --entrypoint /bin/sh docker.io/library/busybox:1.37.0 -c 'echo cargo bay $((6*7))'
```

```text
cargo bay 42
```

The container keeps both fields in its own configuration, so you can check what really ran after the container has stopped. Run a container that prints two words and exits:

```sh
podman run -d --name probe --entrypoint /bin/echo docker.io/library/busybox:1.37.0 probe ready
podman inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}} {{.State.ExitCode}}' probe
```

```text
[/bin/echo] [probe ready] 0
```

The entrypoint is `/bin/echo`, the command is `probe ready`, and the program ended with exit code 0, which means success. `podman logs probe` prints `probe ready`. You can now read the start command of any image and replace either half of it; together with environment variables, that covers every way `podman run` changes what a container does without a new image.

## Common pitfalls

> [!WARNING]
> - `--entrypoint` goes before the image name, and its arguments go after the image name. After the image name it becomes part of the command: with busybox, the runtime looks for a program named `--entrypoint` and fails with ``executable file `--entrypoint` not found in $PATH``.
> - `--entrypoint` clears the command of the image. Give the arguments again after the image name.
> - Words after the nginx image name replace `nginx -g "daemon off;"`. If you type only `nginx`, it starts in the background inside the container and the container stops at once.
