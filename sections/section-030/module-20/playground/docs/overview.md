---
learning_objectives:
- Measure disk use and free space with the prune commands
---
# Playground Guide: Cleaning Up

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. The images `docker.io/library/nginx:1.30.8-alpine`, `docker.io/library/busybox:1.37.0` and `docker.io/valkey/valkey:9.2.1-alpine` are in your store. The playground is yours alone, so you can prune freely. Keep this shell open while you work through the pages of the module.

## Make some leftovers

```sh
podman run -d --name web docker.io/library/nginx:1.30.8-alpine
podman run --name once docker.io/library/busybox:1.37.0 true
mkdir -p ~/build
for v in 1 2 3; do
  printf 'FROM docker.io/library/busybox:1.37.0\nRUN echo %s > /version\n' "$v" > ~/build/Containerfile
  podman build -q -t localhost/app:latest ~/build
done
podman images
podman system df
```

## Prune step by step

```sh
podman container prune
podman image prune
podman images
podman system df
```

## See what -a would do

Read the question and answer `N`:

```sh
podman image prune -a
podman system prune -a
```

## Common pitfalls

> [!WARNING]
> - Answer `N` when the list holds something you need.
> - `-a` removes named images that no container uses.
> - `podman system reset` removes everything, also `web`.
