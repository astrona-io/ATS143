---
title: Terminal walkthrough
order: 10
summary: Run cargo-143 with an env file and one -e override, run beacon-143 with quiet entrypoint logs, and run probe-143 with a new entrypoint.
---
# Set Environment Variables And Override An Entrypoint — Solution

You solve this lab with `podman run` and its options `--env-file`, `-e` and `--entrypoint`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read the env file and the start command of both images:

```sh
cat ~/cargo-143/app.env
podman image inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}}' docker.io/library/nginx:1.30.8-alpine
podman image inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}}' docker.io/library/busybox:1.37.0
```

```text
# settings for the cargo-143 container
CARGO_MODE=bulk
CARGO_LIMIT=40
GREETING=hello world
[/docker-entrypoint.sh] [nginx -g daemon off;]
[] [sh]
```

The file sets `CARGO_LIMIT=40`, so the task needs an `-e` option that replaces it. Every check fails at this point, because no container exists yet.

## Step 2: run cargo-143 with the env file (check `cargo-env`)

Give the file with `--env-file` and the new value with `-e`. Podman applies `-e` after the env file, so `80` wins:

```sh
podman run -d --name cargo-143 --env-file ~/cargo-143/app.env -e CARGO_LIMIT=80 docker.io/library/busybox:1.37.0 sleep 3600
podman exec cargo-143 printenv CARGO_MODE CARGO_LIMIT GREETING
```

```text
bulk
80
hello world
```

The check `cargo-env` passes.

## Step 3: run beacon-143 with quiet entrypoint logs (check `beacon-quiet`)

Set the variable that the entrypoint script reads, and give no words after the image name, so the entrypoint and the command of the image stay:

```sh
podman run -d --name beacon-143 -p 8343:80 -e NGINX_ENTRYPOINT_QUIET_LOGS=1 docker.io/library/nginx:1.30.8-alpine
podman logs beacon-143
curl -s http://localhost:8343/ | grep title
```

`podman logs` shows only lines with `[notice]` from nginx itself and no line that starts with `/docker-entrypoint.sh:`. `curl` prints `<title>Welcome to nginx!</title>`. The check `beacon-quiet` passes.

## Step 4: run probe-143 with a new entrypoint (check `probe-entrypoint`)

`--entrypoint` goes before the image name, and the arguments go after it. Do not add `--rm`, because the check reads the stopped container:

```sh
podman run -d --name probe-143 --entrypoint /bin/echo docker.io/library/busybox:1.37.0 probe ready
podman logs probe-143
podman inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}} {{.State.ExitCode}}' probe-143
```

```text
probe ready
[/bin/echo] [probe ready] 0
```

The check `probe-entrypoint` passes.

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

```sh
astrona submit --watch
```
