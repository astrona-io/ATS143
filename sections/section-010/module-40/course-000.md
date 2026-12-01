# Cleaning Up

Every image you pull, every container you stop and every image you rebuild stays on disk until you remove it. After a few weeks of work, your store can hold many gigabytes that nothing uses any more. Podman can show where the space goes and free it, but some cleanup commands remove much more than you might expect.

This module measures disk use, explains which objects are safe to remove, and frees space with the prune commands. It ends with `podman system reset`, the command that wipes everything.

## What you will learn

After this module, you can:

- read disk use per object type with `podman system df`;
- tell dangling images, unused images and stopped containers apart;
- free space with `podman container prune`, `podman image prune` and `podman system prune`;
- explain why `-a` makes a prune remove images you may still need;
- explain what `podman system reset` deletes, and when not to use it.

## How the module is laid out

You start with **Where The Space Goes**, which reads the disk report and names the kinds of leftovers. **Prune Safely** removes them with the prune commands; a graded lab follows right after it. **Reset Everything** explains the one command that removes all of your Podman data.

## Before you start

You should be able to run, list and remove containers and images. The modules Running Containers and Images And Registries cover both.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine`, `docker.io/library/busybox:1.37.0` and `docker.io/valkey/valkey:9.2.1-alpine` are already stored for `student`. The playground is yours alone, so you can prune freely there. Start it now and keep it running while you read:

<!-- astrona:playground -->
