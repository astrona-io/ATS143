---
learning_objectives:
- Give containers a restart policy and start them after a boot
- Limit, read and change the memory and CPU limits of a container
---
# Playground Guide: Restart Policies And Resource Limits

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. Podman is installed, and the images `docker.io/library/nginx:1.30.8-alpine`, `docker.io/library/busybox:1.37.0` and `docker.io/valkey/valkey:9.2.1-alpine` are in your store. Keep this shell open while you work through the pages of the module.

## Restart policies

```sh
podman run -d --name probe --restart on-failure:3 docker.io/library/busybox:1.37.0 sh -c 'echo starting; exit 1'
podman inspect --format '{{.RestartCount}} {{.State.Status}} {{.State.ExitCode}}' probe
podman run -d --name web --restart always -p 8080:80 docker.io/library/nginx:1.30.8-alpine
podman exec web kill 1
podman inspect --format '{{.State.Status}} {{.RestartCount}}' web
podman stop web
podman ps -a
```

Wait a few seconds after the first command before you read the restart count of `probe`.

## Start after a boot

```sh
systemctl --user enable podman-restart.service
systemctl --user is-enabled podman-restart.service
loginctl show-user student --property=Linger
```

## Memory and CPU limits

```sh
cat /sys/fs/cgroup/user.slice/user-$(id -u).slice/user@$(id -u).service/cgroup.controllers
podman run -d --name cargo --memory 256m --cpus 0.5 docker.io/valkey/valkey:9.2.1-alpine
podman inspect --format '{{.HostConfig.Memory}} {{.HostConfig.MemorySwap}} {{.HostConfig.NanoCpus}}' cargo
podman stats --no-stream cargo
podman update --memory 128m cargo
podman run --name probe-oom --memory 32m docker.io/library/busybox:1.37.0 sh -c 'head -c 100m /dev/zero | tail'
podman inspect --format '{{.State.ExitCode}} {{.State.OOMKilled}}' probe-oom
```

## Clean up

```sh
podman rm -f probe web cargo probe-oom
```

## Common pitfalls

> [!WARNING]
> - `podman stop` never triggers a restart policy.
> - Enable `podman-restart.service` with `systemctl --user`, not with `sudo`.
> - `--memory` without a unit means bytes.
> - Check `.State.OOMKilled`, not only exit code 137.
