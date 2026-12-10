---
title: Why it works
order: 20
summary: How a docker-archive keeps several images with their names, why the loaded image is the one from the file, and how a manifest list and its push work.
---
# Move Images As Archives And Push A Multi-Arch Manifest List — Why It Works

This page explains what each command does and how the checks read the result back.

## One archive, several images

`podman save` reads the images from your store and writes them into a tar file. The default format, `docker-archive`, writes a file `manifest.json` with one entry per image. Each entry names the image configuration, whose digest is the image ID, and lists the image names under `RepoTags`. The option `-m` lets Podman put more than one image into the file; the `oci-archive` format holds one image only. The check reads `manifest.json` from your archive and compares each entry with the image ID of `docker.io/library/busybox:1.37.0` and `quay.io/podman/hello:latest` in your store.

## Loading keeps the name and the ID

`podman load` reads the archive and stores each image with the names in `RepoTags`. The image in `~/incoming-143/tool-143.tar` is a small image of its own, so its ID differs from every other image in your store. The check compares the ID of `localhost/tool-143:2.0` with the configuration named in the incoming archive. A tag on another image does not pass.

## The manifest list

`podman manifest create` makes an empty list in your store. `podman manifest add` reads each image from the registry through the `docker://` transport, takes the platform from the image configuration and adds an entry with the digest of the image. The drop-in file in `/etc/containers/registries.conf.d` marks `localhost:5000` as `insecure = true`, so neither command needs `--tls-verify=false`.

`podman manifest push` writes the list to the registry under its own name, because you gave no second name. With `--all`, the default, it first copies every image the list names into the repository `multi-143`, then writes the list. The check asks the registry for the tag `1.0` with an `Accept` header for image indexes, compares the two entries with the digests of `base/busybox-143:amd64` and `base/busybox-143:arm64`, and asks for each image by digest in `multi-143`.
