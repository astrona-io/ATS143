---
title: Common mistakes
order: 30
summary: The mistakes the checks reject, with the symptom and the fix for each.
---
# Run, Inspect And Remove A Web Server — Common Mistakes

These are the mistakes that make a check fail, with what you see and how to fix it.

## Ports in the wrong order

Symptom: `web-running` fails although `web-143` is running.

`-p 80:8143` publishes host port 80 to container port 8143, and a rootless user cannot use host port 80. The host port comes first: remove the container with `podman rm -f web-143` and run it again with `-p 8143:80`.

## The redirect runs on the host

Symptom: `health-page` fails, and a file `/usr/share/nginx/html/health.txt` is missing in the container, or you see `Permission denied`.

`podman exec web-143 echo ready > /usr/share/nginx/html/health.txt` lets your own shell handle `>`. Wrap the command: `podman exec web-143 sh -c 'echo ready > /usr/share/nginx/html/health.txt'`.

## A short image ID

Symptom: `image-id` fails although the file holds an ID.

The `IMAGE ID` column of `podman images` shows 12 characters. Save the full ID with `podman inspect --format '{{.Image}}' web-143`.

## The container was started in the foreground

Symptom: your terminal shows nginx log lines and does not return; after Ctrl+C, `web-running` fails.

Without `-d`, the container is attached to your terminal and Ctrl+C stops it. Remove it with `podman rm web-143` and run it again with `-d`.

## Removing the image too

Symptom: `old-removed` fails with a message about the busybox image.

The task removes only the container. Pull the image back with `podman pull docker.io/library/busybox:1.37.0`.
