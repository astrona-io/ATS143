---
title: Why it works
order: 20
summary: Why a push needs a name on the target registry, how the check proves the pushed image is the source image, and why rmi by name keeps the originals.
---
# Push Images From Two Registries To The Lab Registry — Why It Works

This page explains what each command does and how the checks read the result back.

## A name picks the registry

`podman push` has no option for the target registry: it reads the registry from the image name. `podman tag` adds the name `localhost:5000/apps/hello-143:1.0` to the hello image, so the push goes to `localhost:5000`, into the repository `apps/hello-143` with the tag `1.0`. The tag command copies nothing; the old and the new name share one image ID.

The lab registry uses plain HTTP. The drop-in file `/etc/containers/registries.conf.d/50-lab-registry.conf` marks `localhost:5000` as `insecure = true`, so `podman push` needs no `--tls-verify=false`.

## How the check knows it is the right image

A registry stores a manifest for each tag. The manifest names the config of the image by its digest, and that digest is the image ID that Podman shows. The check reads the manifest of each new tag from the registry and compares its config digest with the ID of `quay.io/podman/hello:latest` or `docker.io/library/busybox:1.37.0` in your store. Pushing another image under the right name fails the check.

## Removing a name keeps the image

`podman rmi` with a name removes that name only. Each image still has its original name, so Podman prints `Untagged:` and keeps the image. With an image ID, `podman rmi` would remove every name of the image, including the original one. The registry keeps its copy either way.
