---
title: Terminal walkthrough
order: 10
summary: Tag both images with a localhost:5000 name, push them, check the registry with curl and remove the new names again.
---
# Push Images From Two Registries To The Lab Registry — Solution

You solve this lab with `podman tag`, `podman push` and `podman rmi`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List your images and ask the registry what it holds:

```sh
podman images
curl -s http://localhost:5000/v2/_catalog
```

`podman images` lists `quay.io/podman/hello` and `docker.io/library/busybox`. The registry answers `{"repositories":[]}`. Every check fails at this point.

## Step 2: push the hello image (check `pushed-hello`)

Give the image a name on the lab registry, then push it:

```sh
podman tag quay.io/podman/hello:latest localhost:5000/apps/hello-143:1.0
podman push localhost:5000/apps/hello-143:1.0
curl -s http://localhost:5000/v2/apps/hello-143/tags/list
```

```text
{"name":"apps/hello-143","tags":["1.0"]}
```

The check `pushed-hello` passes.

## Step 3: push the busybox image (check `pushed-busybox`)

```sh
podman tag docker.io/library/busybox:1.37.0 localhost:5000/tools/busybox-143:1.37.0
podman push localhost:5000/tools/busybox-143:1.37.0
curl -s http://localhost:5000/v2/tools/busybox-143/tags/list
```

```text
{"name":"tools/busybox-143","tags":["1.37.0"]}
```

The check `pushed-busybox` passes.

## Step 4: remove the new names (check `local-tags-removed`)

Remove the two `localhost:5000` names by name, not by image ID:

```sh
podman rmi localhost:5000/apps/hello-143:1.0 localhost:5000/tools/busybox-143:1.37.0
podman images
```

Podman prints two `Untagged:` lines and no `Deleted:` line, because both images still have their original names. `podman images` again lists only `quay.io/podman/hello` and `docker.io/library/busybox`. The check `local-tags-removed` passes.

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

```sh
astrona submit --watch
```
