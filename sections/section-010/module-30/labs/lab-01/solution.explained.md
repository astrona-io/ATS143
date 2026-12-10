---
title: Why it works
order: 20
summary: How Podman builds the environment from the env file and -e, and how the entrypoint and the command of each container come together.
---
# Set Environment Variables And Override An Entrypoint — Why It Works

This page explains what each command changes and what the checks read back.

## The env file and the -e option

`--env-file` makes Podman read `~/cargo-143/app.env` line by line. It skips the line that starts with `#` and adds `CARGO_MODE=bulk`, `CARGO_LIMIT=40` and `GREETING=hello world` to the container. Podman then applies every `-e` option, so `-e CARGO_LIMIT=80` replaces the value `40`. The order is fixed: the image first, then the env files, then `-e`. The order of the options on the command line does not change it.

Podman saves the final list in the container configuration when it creates the container. The check `cargo-env` reads that list with `podman inspect` and also runs `printenv CARGO_LIMIT` inside the running container. The words `sleep 3600` replace the command `sh` of busybox, so the container keeps running for an hour.

## The quiet nginx entrypoint

The nginx image has the entrypoint `/docker-entrypoint.sh` and the command `nginx -g "daemon off;"`. Without words after the image name, Podman runs the script with the command as its arguments. The script runs its setup scripts, then replaces itself with nginx. It prints a line for each step, unless `NGINX_ENTRYPOINT_QUIET_LOGS` has a value. With `-e NGINX_ENTRYPOINT_QUIET_LOGS=1`, the script still does every step but prints nothing, so conmon, the Podman process that saves the output of the container, saves only the nginx lines.

The check `beacon-quiet` reads the entrypoint and the command from `podman inspect` to make sure they are still the ones of the image. It then reads `podman logs` and asks nginx for its start page on port 8343.

## The new entrypoint

`--entrypoint /bin/echo` replaces the entrypoint of busybox and clears its command. The words `probe ready` after the image name become the new command, so the container runs `/bin/echo probe ready`. `echo` prints the two words and exits with code 0, and the container stops. Because the run has no `--rm`, Podman keeps the stopped container, and the check `probe-entrypoint` reads its entrypoint, command, exit code and log.
