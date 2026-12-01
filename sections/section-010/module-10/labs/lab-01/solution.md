---
title: Terminal walkthrough
order: 10
summary: Run web-143 with a published port, write a page inside it, save its image ID with podman inspect and remove old-143.
---
# Run, Inspect And Remove A Web Server — Solution

You solve this lab with `podman run`, `podman exec`, `podman inspect` and `podman rm`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List every container, running or stopped, and the images in your store:

```sh
podman ps -a
podman images
```

`podman ps -a` shows `old-143` with the status `Exited (0)`. Every check fails at this point, because `web-143` does not exist yet.

## Step 2: run the web server (check `web-running`)

Run nginx in the background, give it the name `web-143` and publish host port 8143 to container port 80:

```sh
podman run -d --name web-143 -p 8143:80 docker.io/library/nginx:1.30.8-alpine
podman ps
```

`podman ps` shows `web-143` with the status `Up` and the ports `0.0.0.0:8143->80/tcp`. The check `web-running` passes.

## Step 3: write the page inside the container (check `health-page`)

Run a shell command inside the running container. The quotes keep the `>` inside the container:

```sh
podman exec web-143 sh -c 'echo ready > /usr/share/nginx/html/health.txt'
curl -s http://localhost:8143/health.txt
```

```text
ready
```

The check `health-page` passes.

## Step 4: save the image ID (check `image-id`)

The field `.Image` of the container report holds the full ID of its image:

```sh
mkdir -p ~/web-143
podman inspect --format '{{.Image}}' web-143 > ~/web-143/image-id.txt
cat ~/web-143/image-id.txt
```

The file holds one line of 64 hexadecimal characters. The check `image-id` passes.

## Step 5: remove the old container (check `old-removed`)

`old-143` has exited, so `podman rm` removes it without `-f`:

```sh
podman rm old-143
podman ps -a
```

`podman rm` prints `old-143`, and `podman ps -a` now lists only `web-143`. The busybox image stays in your store. The check `old-removed` passes.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

```sh
astrona submit --watch
```
