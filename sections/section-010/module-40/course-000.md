# Restart Policies And Resource Limits

A container that runs a service must keep running. When its main program crashes, something has to start it again. A container must also not take all the memory or all the processor time of the machine, or it slows down every other program on it.

This module covers both problems. You give containers a restart policy, so Podman starts them again when their main program ends, and you turn on the service that starts them after the machine boots. Then you limit the memory and processor time a container may use, read those limits back and change them on a running container.

## What you will learn

After this module, you can:

- choose a restart policy with `--restart`: `no`, `on-failure`, `always` or `unless-stopped`;
- read the policy and the restart count of a container with `podman inspect`;
- explain why `podman stop` does not trigger a restart;
- start containers with a restart policy after a boot with the user unit `podman-restart.service`;
- limit memory with `--memory` and processor time with `--cpus`, and read the limits with `podman inspect` and `podman stats`;
- explain what happens when a container uses more memory than its limit;
- change the limits of a running container with `podman update`.

## How the module is laid out

You start with **Restart Policies**, where Podman starts a container again after its main program ends, and after a boot. **Memory And CPU Limits** then caps the resources of a container and changes the caps while it runs. A graded lab follows right after it and covers both parts.

## Before you start

You should be able to run a container in the background with `podman run -d`, give it a name, publish a port and list containers with `podman ps -a`. You should also know that `podman inspect --format` prints single fields of a container, such as `{{.State.Status}}`.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on and Podman 6.1.3 installed. You are logged in as `student`, a normal user with a systemd user session that keeps running after you log out. The images `docker.io/library/nginx:1.30.8-alpine`, `docker.io/library/busybox:1.37.0` and `docker.io/valkey/valkey:9.2.1-alpine` are already stored for `student`. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
