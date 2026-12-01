# Running Containers

A container is a program that runs from an image, with its own files, its own process list and its own network. Most of your daily work with Podman is managing such containers: you start them, check on them, look inside them and remove them when you are done.

This module runs a real web server, nginx, as a container. You start it in the background, publish its port, read its logs and run commands inside it. Then you stop it, start it again and remove it.

## What you will learn

After this module, you can:

- start a container in the background with `podman run -d`, give it a name and publish a port;
- run a short command in the foreground with `-it` and remove the container on exit with `--rm`;
- list containers with `podman ps` and `podman ps -a`;
- read the output of a container with `podman logs` and run a command inside it with `podman exec`;
- read settings with `podman inspect` and watch processes and resources with `podman top` and `podman stats`;
- stop, start and remove containers.

## How the module is laid out

You start with **Run And List Containers**, where you start containers in the background and in the foreground. **Look Inside A Container** reads logs, runs commands inside a container and inspects its settings. **Stop, Start And Remove** ends the life of a container. A graded lab follows right after it, where you run, inspect and remove a web server.

## Before you start

You should know what an image and a container are, and how to run a command in a terminal. You do not need to know nginx: it is only the program inside the container.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are already stored for `student`, so your containers start without a download. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
