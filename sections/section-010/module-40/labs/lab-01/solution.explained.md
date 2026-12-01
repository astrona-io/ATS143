---
title: Why it works
order: 20
summary: Why the prunes without -a keep the named images, and why the valkey image needs its own podman rmi.
---
# Free Disk Space Without Losing Work — Why It Works

This page explains what each step removes and what the checks look at.

## Stopped containers

`podman container prune` removes every container that does not run. `svc-143` runs, so it stays. The check lists containers with the status `exited` or `created` and expects none.

## Dangling images

Each build of `localhost/app-143:latest` made a new image and moved the name to it. The two earlier images kept no name, so they became dangling. `podman image prune` without `-a` removes only images without a name. `localhost/app-143:latest`, `localhost/keep-143:1.0` and the pulled images keep their names, so they stay. The check lists images with the filter `dangling=true` and expects none.

Prune the containers first: a stopped container keeps its image in use, and an image in use is never pruned.

## The unused valkey image

The valkey image has a name, so no prune without `-a` removes it. `podman image prune -a` would, but it would also remove `localhost/keep-143:1.0` and `localhost/app-143:latest`, because no container uses them either. `podman rmi` with the name removes only the image you chose.

## The guards

Every check first confirms that `svc-143` runs and that `localhost/keep-143:1.0`, `localhost/app-143:latest` and the nginx image still exist. A prune with `-a`, `podman system reset` or a forced removal of `svc-143` fails every check, even though it frees more space.
