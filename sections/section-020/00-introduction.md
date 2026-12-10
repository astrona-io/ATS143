# Images And Registries

Every container starts from an image. An image is a read-only set of file system layers plus settings, such as the program to start and the environment variables, and a registry is a server that stores images and hands them out. Knowing how Podman finds, names, stores and moves images saves you from pulling the wrong image or failing to pull at all.

This section covers images from their name to their bytes. You pull images by their full name, read what an image holds before you run it, sign in to a registry that needs a password, and move images to a machine without a registry at all.

## What you will learn

The section moves from finding an image to moving it between machines:

- **Images And Registries.** Use fully qualified image names, understand short names and `registries.conf`, and pull, tag, push and remove images.
- **Look Inside An Image.** Read the settings and layers of an image with `podman image inspect` and `podman history`, and read an image in a registry with `skopeo inspect` without pulling it.
- **Private Registries.** Sign in with `podman login`, see where Podman keeps the credentials in `auth.json`, and use a registry that serves plain HTTP or a certificate of its own.
- **Save, Load And Multi-Arch Manifests.** Copy images to a file with `podman save` and back with `podman load`, and group images for several processor types in a manifest list with `podman manifest`.

## How this section works

Each module has its own playground: a private Fedora Linux virtual machine where you work as the normal user `student`, with Podman already installed. Start it from the first page of the module and keep it running while you read, because every page has commands to try.

When a page teaches a skill you can be graded on, a lab comes right after it. A lab gives you a short task on a fresh machine and checks your result. Each module ends with a summary and a short quiz.

## By the end of this section

You will be able to:

- pull an image by its fully qualified name, tag it and push it to a registry;
- explain how Podman resolves a short image name;
- read the settings, layers and digest of an image, both locally and in a registry;
- sign in to a private registry and push to it;
- save images to an archive, load them on another machine and build a manifest list.
