---
title: Common mistakes
order: 30
summary: The mistakes the checks reject, with the symptom and the fix for each.
---
# Set Environment Variables And Override An Entrypoint — Common Mistakes

These are the mistakes that make a check fail, with what you see and how to fix it.

## Changing the env file

Symptom: `cargo-env` may pass, but the task says not to change the file. Fix: leave `CARGO_LIMIT=40` in the file and give `-e CARGO_LIMIT=80` on the command line. A variable from `-e` always replaces the same name from an env file.

## Options after the image name

Symptom: `podman run` fails with an error such as ``executable file `--env-file` not found in $PATH``, or the container runs the wrong program. Fix: put `--env-file`, `-e`, `-p` and `--entrypoint` before the image name. Everything after the image name becomes the command.

## No command for cargo-143

Symptom: `cargo-env` fails with "Container cargo-143 must be running". Without `sleep 3600`, busybox runs `sh`, which exits at once in the background. Fix: remove the container with `podman rm cargo-143` and run it again with `sleep 3600` after the image name.

## An empty variable for beacon-143

Symptom: `beacon-quiet` fails with "The log of beacon-143 still has lines from /docker-entrypoint.sh". `-e NGINX_ENTRYPOINT_QUIET_LOGS` without `=1` copies the variable from your shell, and your shell does not have it. Fix: run `podman rm -f beacon-143` and start it again with `-e NGINX_ENTRYPOINT_QUIET_LOGS=1`.

## A command for beacon-143

Symptom: `beacon-quiet` fails with "beacon-143 must keep the command of the image", or the container stops at once. Words after the nginx image name replace `nginx -g "daemon off;"`. Fix: run `podman rm -f beacon-143` and start it again with nothing after the image name.

## --rm or the wrong arguments for probe-143

Symptom: `probe-entrypoint` fails with "Missing container probe-143" after a run with `--rm`. A run with `--entrypoint '/bin/echo probe ready'` fails with ``executable file `/bin/echo probe ready` not found``, because Podman looks for one program with that whole name, and the check fails with "probe-143 must use the entrypoint /bin/echo". Fix: run `podman rm probe-143` if it exists, then run it again without `--rm`, with `--entrypoint /bin/echo` before the image name and `probe ready` after it.
