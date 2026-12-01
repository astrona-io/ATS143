# Containers And Images

Most of the time you spend with Podman goes to a few everyday tasks: start a container, look at what it does, stop it and remove it again. Behind every container is an image, and images come from registries. Knowing how Podman finds, names and stores images saves you from many confusing errors.

This section covers that everyday work. You run and inspect a web server, pull images from more than one registry and push your own copy to a registry. If you know Docker, you see which of your habits carry over unchanged and where Podman works differently. Last, you learn to see how much disk space Podman uses and how to free it without losing an image you still need.

## What you will learn

The section moves from single containers to the whole store:

- **Running Containers.** Start containers in the background and in the foreground, read their logs, run commands inside them, and stop, start and remove them.
- **Images And Registries.** Use fully qualified image names, understand short names and `registries.conf`, and pull, tag, push and remove images.
- **Coming From Docker.** Use the `docker` alias, run a Compose file with `podman compose`, and turn on the Docker-compatible API socket.
- **Cleaning Up.** Measure disk use with `podman system df` and free space with the prune commands.

## How this section works

Each module has its own playground: a private Fedora Linux virtual machine where you work as the normal user `student`, with Podman already installed. Start it from the first page of the module and keep it running while you read, because every page has commands to try.

When a page teaches a skill you can be graded on, a lab comes right after it. A lab gives you a short task on a fresh machine and checks your result. Each module ends with a summary and a short quiz.

## By the end of this section

You will be able to:

- run a container in the background, publish a port and read its logs;
- run a command inside a running container and inspect its settings;
- stop, start and remove containers;
- pull an image by its fully qualified name, tag it and push it to a registry;
- explain how Podman resolves a short image name;
- run a Docker Compose file with Podman and reach the Docker-compatible API socket;
- free disk space with the prune commands without removing an image you need.
