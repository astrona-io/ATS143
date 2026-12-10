---
title: Terminal walkthrough
order: 10
summary: Save two images into one archive with podman save -m, load the incoming archive, then create, fill and push a manifest list with podman manifest.
---
# Move Images As Archives And Push A Multi-Arch Manifest List — Solution

You solve this lab with `podman save`, `podman load` and the `podman manifest` commands. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List your images, the incoming archive and what the registry holds:

```sh
podman images
ls -l ~/incoming-143
curl -s http://localhost:5000/v2/_catalog
```

`podman images` lists `docker.io/library/busybox` and `quay.io/podman/hello`, but no `localhost/tool-143`. The registry lists the repository `base/busybox-143`. Every check fails at this point.

## Step 2: save both images into one archive (check `archive-saved`)

Several images in one file need `-m`, which works with the default `docker-archive` format:

```sh
mkdir -p ~/backup-143
podman save -m -o ~/backup-143/images.tar docker.io/library/busybox:1.37.0 quay.io/podman/hello:latest
tar -xOf ~/backup-143/images.tar manifest.json
```

`manifest.json` holds two entries, one with `"RepoTags":["docker.io/library/busybox:1.37.0"]` and one with `"RepoTags":["quay.io/podman/hello:latest"]`. The check `archive-saved` passes.

## Step 3: load the incoming archive (check `image-loaded`)

```sh
podman load -i ~/incoming-143/tool-143.tar
podman images localhost/tool-143
```

`podman load` ends with `Loaded image: localhost/tool-143:2.0`, and `podman images` lists the image. The check `image-loaded` passes.

## Step 4: build and push the manifest list (check `manifest-pushed`)

Create an empty list, add the two images from the registry, look at the list and push it:

```sh
podman manifest create localhost:5000/multi-143:1.0
podman manifest add localhost:5000/multi-143:1.0 docker://localhost:5000/base/busybox-143:amd64
podman manifest add localhost:5000/multi-143:1.0 docker://localhost:5000/base/busybox-143:arm64
podman manifest inspect localhost:5000/multi-143:1.0
podman manifest push localhost:5000/multi-143:1.0
```

`podman manifest inspect` shows two entries: one with `"architecture": "amd64"` and one with `"architecture": "arm64"` and `"variant": "v8"`. The push copies both images and then writes the list. Ask the registry for the list:

```sh
curl -s -H 'Accept: application/vnd.oci.image.index.v1+json' http://localhost:5000/v2/multi-143/manifests/1.0
```

The answer is the same list of two entries. The check `manifest-pushed` passes.

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

```sh
astrona submit --watch
```
