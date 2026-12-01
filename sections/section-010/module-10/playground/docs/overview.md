---
learning_objectives:
- Run, inspect, stop, start and remove containers
---
# Playground Guide: Running Containers

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. Podman is installed, and the images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in your store. Keep this shell open while you work through the pages of the module.

## Run and list

```sh
podman run -d --name web -p 8080:80 docker.io/library/nginx:1.30.8-alpine
podman ps
curl -s http://localhost:8080 | grep title
podman run --rm docker.io/library/busybox:1.37.0 echo hello from busybox
podman run --rm -it docker.io/library/busybox:1.37.0 sh
```

Type `exit` to leave the busybox shell.

## Look inside

```sh
podman logs --tail 5 web
podman exec web nginx -v
podman exec web sh -c 'echo ready > /usr/share/nginx/html/health.txt'
curl -s http://localhost:8080/health.txt
podman inspect --format '{{.State.Status}} {{.Image}}' web
podman top web
podman stats --no-stream web
```

## Stop, start and remove

```sh
podman stop web
podman ps -a
podman start web
podman rm -f web
podman ps -a
```

## Common pitfalls

> [!WARNING]
> - Options go before the image name.
> - A rootless container cannot publish a host port below 1024.
> - `podman exec` needs a running container.
