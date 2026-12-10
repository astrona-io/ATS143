# Save, Load And Multi-Arch Manifests

Most of the time an image travels through a registry: you push it from one machine and pull it on another. Sometimes no registry is in reach, for example on a machine without internet access. Podman can then write an image to a single file and read it back on the other side.

Images also differ by processor. A server with an Intel or AMD processor needs another build of an image than a server with an ARM processor. A manifest list lets one image name point to a build for each processor, so every machine pulls the build that fits it. This module shows both: images as files, and one name for several processor types.

## What you will learn

After this module, you can:

- write one or more images to an archive file with `podman save`, and choose the archive format;
- read an archive back into your store with `podman load`;
- tell `podman save` apart from `podman export`, which writes only the file system of a container;
- explain what a manifest list is and how Podman picks the right image from it;
- build a manifest list with `podman manifest create` and `podman manifest add`, read it with `podman manifest inspect` and push it with `podman manifest push`.

## How the module is laid out

You start with **Save And Load Images**, where you write images to archive files, look inside one and load it back. **Multi-Arch Manifests** then explains how one image name serves several processor types, and you build and push a manifest list of your own. A graded lab follows right after it.

## Before you start

You should know how to pull, tag and push an image, and what the registry, repository and tag parts of an image name are. An image is the read-only package of files and settings that a container starts from. A registry is a server that stores images and hands them out.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `quay.io/podman/hello:latest` and `docker.io/library/busybox:1.37.0` are already stored for `student`. A private registry runs on `localhost:5000`, and Podman is set up to reach it over plain HTTP. The registry already holds two builds of busybox, one for `amd64` and one for `arm64` processors. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
