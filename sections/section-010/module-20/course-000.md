# Working Inside Containers

A running container is not a closed box. You often need to find one line in its output, run a command as a certain user inside it, type into its main program, or move a file in or out of it. Podman has a command for each of these jobs, and each one has options that save you time.

This module goes past the first look at a container. You filter logs by time, run commands inside a container as another user and in another folder, connect your terminal to the main program and leave it again, and copy files between the host and a container.

## What you will learn

After this module, you can:

- print only the log lines you need with `podman logs --since`, `--until`, `--tail` and `-t`, also from a stopped container;
- run a command inside a container with `podman exec -u`, `-w` and `-e`, and read its exit code;
- connect to the main program of a container with `podman attach` and leave it running with the detach keys;
- copy files and folders between the host and a container with `podman cp`;
- list the files that changed inside a container with `podman diff`.

## How the module is laid out

You start with **Logs And Exec In Depth**, which filters logs and runs commands inside a container with your own user, folder and variables. **Attach And Detach** connects your terminal to the main program of a container and leaves it again without stopping it. **Copy Files In And Out** moves files between the host and a container and shows what changed inside. A graded lab follows right after it.

## Before you start

You should be able to run a container in the background with `podman run -d --name`, list it with `podman ps` and remove it with `podman rm -f`. `podman logs <name>` prints what a container wrote, and `podman exec <name> <command>` runs one more program inside a running container.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are already stored for `student`, so your containers start without a download. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
