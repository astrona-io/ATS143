---
title: Common mistakes
order: 30
summary: The mistakes the checks reject, with the symptom and the fix for each.
---
# Push Images From Two Registries To The Lab Registry — Common Mistakes

These are the mistakes that make a check fail, with what you see and how to fix it.

## Pushing without a registry name

Symptom: `podman push` asks for a login to `docker.io`, or fails with `requested access to the resource is denied`.

The image name has no `localhost:5000` part, so Podman pushes to the registry in the original name. Tag the image with the full `localhost:5000/...` name first and push that name.

## A different repository or tag

Symptom: `pushed-hello` or `pushed-busybox` fails with "has no tag".

The names must match exactly: `localhost:5000/apps/hello-143:1.0` and `localhost:5000/tools/busybox-143:1.37.0`. Check with `curl -s http://localhost:5000/v2/_catalog`, tag again with the right name and push.

## The wrong source image

Symptom: a push check fails with "is not quay.io/podman/hello:latest" or "is not docker.io/library/busybox:1.37.0".

You tagged another image with the new name. Tag the right image again; `podman tag` moves the name. Then push again.

## Removing by image ID

Symptom: `local-tags-removed` fails with "Keep the image".

`podman rmi ad4f11f7c85f` removes every name of the image, also the original one. Pull the original back, for example `podman pull docker.io/library/busybox:1.37.0`, and remove only the `localhost:5000` names.

## Using sudo

Symptom: the checks do not see your images.

`sudo podman` works with root's store. Run every command as `student`.
