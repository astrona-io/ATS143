---
title: Why it works
order: 20
summary: How the run options, the shell inside podman exec and the inspect template each produce the result the checks look for.
---
# Run, Inspect And Remove A Web Server — Why It Works

This page explains what each command changes and what the checks read back.

## The run options

`-d` starts the container in the background, so nginx keeps running after `podman run` returns. `--name web-143` sets the name every later command and every check uses. `-p 8143:80` asks Podman to forward connections on host port 8143 to port 80 inside the container. The host port comes first. Port 8143 is above 1024, so a rootless user may publish it.

The check reads the container report: the state must be running, the image name must be `docker.io/library/nginx:1.30.8-alpine`, and the port bindings must map `80/tcp` to host port 8143.

## The page inside the container

`podman exec` starts one more process in the running container. With `sh -c '...'`, the shell inside the container reads the whole quoted line, so the `>` creates the file in the container's `/usr/share/nginx/html`, the folder nginx serves. Without the quotes, your own shell would handle `>` and write a file on the host instead.

The check reads the file inside the container and fetches `http://localhost:8143/health.txt`, so both the page and the published port must work.

## The image ID

Every container records the ID of the image it was created from. `podman inspect --format '{{.Image}}'` prints that full ID. `podman images` shows only the first 12 characters, which is not the full ID. The check compares your file with the same field.

## Removing the old container

`podman rm` removes a stopped container with its files and logs. The image it came from stays in the store, because images and containers are separate objects. The check makes sure `old-143` is gone and the busybox image is still there.
