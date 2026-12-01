---
title: Terminal walkthrough
order: 10
summary: Remove stopped containers with podman container prune, dangling images with podman image prune, and the valkey image with podman rmi.
---
# Free Disk Space Without Losing Work — Solution

You solve this lab with two prune commands without `-a` and one `podman rmi`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

```sh
podman system df
podman ps -a
podman images
```

`podman ps -a` lists `svc-143` as `Up` and the two `scratch-143` containers as `Exited`. `podman images` lists two images with `<none>` as name and tag, next to `localhost/app-143`, `localhost/keep-143`, busybox, nginx and valkey. Every check fails at this point.

## Step 2: remove the stopped containers (check `stopped-removed`)

```sh
podman container prune
```

Answer `y`. Podman prints the IDs of the two removed containers. `podman ps -a` now lists only `svc-143`. The check `stopped-removed` passes.

## Step 3: remove the dangling images (check `dangling-removed`)

```sh
podman image prune
```

The question says `This command removes all dangling images.` Answer `y`. `podman images --filter dangling=true` now lists nothing, and every named image is still there. The check `dangling-removed` passes.

## Step 4: remove the valkey image (check `unused-removed`)

Remove this one image by its name, not with `-a`:

```sh
podman rmi docker.io/valkey/valkey:9.2.1-alpine
podman system df
```

The check `unused-removed` passes, and `podman system df` shows less reclaimable space.

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

```sh
astrona submit --watch
```
