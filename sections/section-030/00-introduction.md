# Docker And Housekeeping

Many people come to Podman after years of Docker. Podman uses the same command names and runs the same images, but it has no daemon, a background service that runs all containers, and it runs containers as your own user. Knowing what carries over and what does not lets you move your scripts, Compose files and tools without surprises.

This section also covers the work that keeps a machine healthy. Images, stopped containers and unused volumes stay on disk until you remove them, so you learn to see where the space goes and to free it without losing anything you still need.

## What you will learn

The section moves from Docker habits to a clean machine:

- **Coming From Docker.** Use the `docker` alias, run a Compose file with `podman compose`, turn on the Docker-compatible API socket and choose between the `podman-compose` and `docker-compose` providers.
- **Cleaning Up.** Measure disk use with `podman system df`, free space with the prune commands and know what `podman system reset` deletes.

## How this section works

Each module has its own playground: a private Fedora Linux virtual machine where you work as the normal user `student`, with Podman already installed. Start it from the first page of the module and keep it running while you read, because every page has commands to try.

When a page teaches a skill you can be graded on, a lab comes right after it. A lab gives you a short task on a fresh machine and checks your result. Each module ends with a summary and a short quiz.

## By the end of this section

You will be able to:

- make `docker` commands run Podman and name the main differences;
- run a Compose file with Podman and reach the Docker-compatible API socket;
- choose the compose provider and explain how each one reaches Podman;
- free disk space with the prune commands without removing an image you need.
