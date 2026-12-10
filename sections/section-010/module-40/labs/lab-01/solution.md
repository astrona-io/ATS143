---
title: Terminal walkthrough
order: 10
summary: Run beacon-143 with the policy always, enable podman-restart.service, run cargo-143 with memory and CPU limits and lower the memory limit of probe-143 with podman update.
---
# Keep Containers Running And Limit Their Resources — Solution

You solve this lab with `podman run`, `systemctl --user` and `podman update`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List every container, read the memory limit of `probe-143` and the state of the restart unit:

```sh
podman ps -a
podman inspect --format '{{.HostConfig.Memory}}' probe-143
systemctl --user is-enabled podman-restart.service
```

`probe-143` runs, and its memory limit is `0`, which means no limit. The unit prints `disabled`. Every check fails at this point.

## Step 2: run beacon-143 with a restart policy (check `beacon-always`)

Start nginx in the background with the policy `always` and the published port:

```sh
podman run -d --name beacon-143 --restart always -p 8343:80 docker.io/library/nginx:1.30.8-alpine
podman inspect --format '{{.HostConfig.RestartPolicy.Name}}' beacon-143
```

```text
always
```

## Step 3: start the containers after a boot (check `restart-on-boot`)

Enable the user unit that starts containers with a restart policy at boot. Run it as `student`, without `sudo`:

```sh
systemctl --user enable podman-restart.service
systemctl --user is-enabled podman-restart.service
```

```text
enabled
```

Lingering is already on for `student`, so systemd starts the user session, and with it the unit, at boot.

## Step 4: run cargo-143 with limits (check `cargo-limits`)

Start valkey with a memory limit of 256 MiB and half a processor, then read both limits:

```sh
podman run -d --name cargo-143 --memory 256m --cpus 0.5 docker.io/valkey/valkey:9.2.1-alpine
podman inspect --format '{{.HostConfig.Memory}} {{.HostConfig.NanoCpus}}' cargo-143
```

```text
268435456 500000000
```

## Step 5: lower the memory limit of probe-143 (check `probe-memory`)

Change the limit of the running container without creating it again:

```sh
podman update --memory 128m probe-143
podman inspect --format '{{.HostConfig.Memory}}' probe-143
```

```text
134217728
```

## Step 6: submit

Every check is green in the second terminal now. Submit the lab:

```sh
astrona submit --watch
```
