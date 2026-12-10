# Running Containers

Most of the time you spend with Podman goes to a few everyday tasks: start a container, look at what it does, stop it and remove it again. A container is a process that Podman starts from an image, with its own file system, its own process list and its own network settings. Knowing how to control that process saves you from many confusing errors.

This section covers that everyday work. You run and inspect a web server, work inside a running container, decide which program a container starts and with which settings, and keep a container running within the memory and processor time you give it.

## What you will learn

The section moves from starting one container to controlling how it runs:

- **Running Containers.** Start containers in the background and in the foreground, read their logs, run commands inside them, and stop, start and remove them.
- **Working Inside Containers.** Follow the output of a container, run commands in it with `podman exec`, connect to it with `podman attach` and copy files in and out with `podman cp`.
- **Environment, Entrypoint And Command.** Pass environment variables to a container and choose the program it starts with `--entrypoint` and the command after the image name.
- **Restart Policies And Resource Limits.** Let Podman restart a container that stops with `--restart`, and limit its memory and processor time with `--memory` and `--cpus`.

## How this section works

Each module has its own playground: a private Fedora Linux virtual machine where you work as the normal user `student`, with Podman already installed. Start it from the first page of the module and keep it running while you read, because every page has commands to try.

When a page teaches a skill you can be graded on, a lab comes right after it. A lab gives you a short task on a fresh machine and checks your result. Each module ends with a summary and a short quiz.

## By the end of this section

You will be able to:

- run a container in the background, publish a port and read its logs;
- run a command inside a running container, attach to it and copy files to and from it;
- set environment variables and override the entrypoint and the command of an image;
- give a container a restart policy and limit its memory and processor time;
- stop, start and remove containers.
