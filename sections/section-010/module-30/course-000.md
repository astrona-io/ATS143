# Environment, Entrypoint And Command

An image decides what a container does when it starts. It names a program to run, the arguments for that program and a set of environment variables. Most of the time these defaults are what you want. When they are not, `podman run` lets you change each one without building a new image.

This module shows where those defaults live and how to replace them. You pass settings to a program with environment variables, read the start command of an image, and run a container with a different command or a different entrypoint.

## What you will learn

After this module, you can:

- set environment variables with `-e NAME=value`, take a value from your own shell with `-e NAME` and read many variables from a file with `--env-file`;
- explain which value wins when the image, an env file and `-e` set the same variable;
- read the variables of a container with `podman exec <container> env` and `podman inspect --format '{{.Config.Env}}'`;
- read the entrypoint and the command of an image with `podman image inspect`;
- replace the command with words after the image name, and replace the entrypoint with `--entrypoint`.

## How the module is laid out

You start with **Environment Variables**, where you give a container its settings from the command line and from a file. **Entrypoint And Command** then looks at the start command of an image and shows how to change it. A graded lab follows right after it.

## Before you start

You should know how to run a container in the background with `podman run -d`, list containers with `podman ps -a` and read output with `podman logs`. An environment variable is a name with a text value, such as `HOME=/home/student`, that a program receives from the process that starts it.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are already stored for `student`, so your containers start without a download. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
