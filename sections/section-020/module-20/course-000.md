# Look Inside An Image

An image is more than a name in `podman images`. It holds a list of file system layers and a configuration: the command a container runs, the port it listens on, its environment variables and its labels. When a container does not behave as you expect, the answer is often in that configuration.

This module reads that information. First you inspect images that are already in your store and read their build history. Then you read the same facts from an image that is still on a registry, without downloading it.

## What you will learn

After this module, you can:

- read the ID, digests, architecture, size and layers of an image with `podman image inspect`;
- read the default command, entrypoint, exposed ports, environment, user and labels of an image, and pick single fields with `--format`;
- read the build steps of an image with `podman history` and tell a build step from a layer;
- read the configuration, labels, digest and tags of an image on a registry with `skopeo inspect` and `skopeo list-tags`, without pulling it;
- read the raw manifest or image index of a registry image with `skopeo inspect --raw`.

## How the module is laid out

You start with **Image Inspect And History**, which reads the configuration and the build steps of images in your store. **Inspect Without Pulling** then asks a registry for the same facts with `skopeo`. A graded lab follows right after it.

## Before you start

You should know that an image name has a registry, a repository and a tag, and that `podman pull` copies an image into your store. You should also be able to run a container from an image. A registry is a server that stores images; your playground runs one on `localhost:5000` over plain HTTP.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are already stored for `student`. A registry runs on `localhost:5000` and holds the image `localhost:5000/tools/probe:2.1`, which is not in your store. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
