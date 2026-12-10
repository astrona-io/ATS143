# Coming From Docker

Podman was built to feel familiar to people who know Docker. Most Docker commands work in Podman with the same name and the same options, Compose files run with `podman compose`, and tools that talk to the Docker API can talk to Podman through a socket.

This module shows how to carry your Docker habits over. You make the `docker` command run Podman, start a two-container application from a Compose file, and turn on the API socket that Docker tools expect.

## What you will learn

After this module, you can:

- make `docker` commands run Podman with a shell alias or the `podman-docker` package;
- name the main differences you notice when you switch: no daemon, rootless by default and careful short names;
- run, list, read and stop a Compose application with `podman compose`;
- choose the compose provider and explain how `docker-compose` reaches Podman through the API socket;
- turn on the rootless API socket with `podman.socket` and point Docker tools at it with `DOCKER_HOST`.

## How the module is laid out

You start with **Docker Habits In Podman**, which maps the Docker command line to Podman. **Compose Files With Podman** runs a Compose application. **The Docker-Compatible API Socket** turns on the socket for tools that need an API. A graded lab follows right after it. **Choose A Compose Provider** closes the module with how Podman picks `podman-compose` or `docker-compose` and how each one reaches Podman.

## Before you start

You should be able to run a container, publish a port and list containers. You do not need Docker installed, and the playground has none.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on, Podman 6.1.3 and `podman-compose` installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/valkey/valkey:9.2.1-alpine` are already stored for `student`. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
