# Images And Registries

Every container starts from an image, and images come from registries: servers that store images and hand them out. Podman can talk to many registries, so the name of an image matters. A full name says exactly where an image comes from. A short name leaves Podman to choose, and Podman is careful about that choice.

This module explains image names, how Podman resolves a short name and where that is configured. Then you pull images from two registries, give them new names, and push them to a registry of your own.

## What you will learn

After this module, you can:

- read the parts of a fully qualified image name: registry, repository, tag and digest;
- explain how Podman resolves a short name, with aliases, search registries and the short-name prompt;
- find the files `registries.conf` and the drop-in folder `registries.conf.d`;
- pull and list images, give an image another name with `podman tag` and push it with `podman push`;
- log in to a registry and remove image names and images with `podman rmi`.

## How the module is laid out

You start with **Image Names And Short Names**, where you take an image name apart and see how Podman handles short names. **Tag, Push And Remove** then moves images between your store and a registry. A graded lab follows right after it.

## Before you start

You should know how to run a container and how to list containers with `podman ps`. The module Running Containers covers both.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `quay.io/podman/hello:latest` and `docker.io/library/busybox:1.37.0` are already stored for `student`. A private registry runs on `localhost:5000`, and Podman is set up to reach it over plain HTTP. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
