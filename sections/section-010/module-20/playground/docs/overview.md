---
learning_objectives:
- Print only the log lines you need with podman logs
- Run a command inside a container as another user with podman exec
- Attach to a container and detach without stopping it
- Copy files between the host and a container with podman cp
---
# Playground Guide: Working Inside Containers

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. Podman is installed, and the images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in your store. Keep this shell open while you work through the pages of the module.

## Filter the logs

Start a busybox container named `probe` that writes a few lines, then read them in different ways:

```sh
podman run -d --name probe docker.io/library/busybox:1.37.0 \
  sh -c 'echo "INFO probe started"; echo "ERROR sensor 7 offline"; echo "INFO waiting"; sleep 3600'
podman logs -t probe
podman logs --tail 1 probe
podman logs --since 10m probe 2>&1 | grep ERROR
podman inspect --format '{{.HostConfig.LogConfig.Type}}' probe
```

## Exec as another user

Start nginx as `beacon` and run commands inside it with another user, folder and variable:

```sh
podman run -d --name beacon -p 8080:80 docker.io/library/nginx:1.30.8-alpine
podman exec -u nginx -w /tmp -e GREETING=hello beacon sh -c 'echo $GREETING > note.txt; pwd; id'
podman exec beacon stat -c '%U %n' /tmp/note.txt
podman exec beacon nosuchcommand; echo "exit code: $?"
```

## Attach and detach

Start a shell as the main program of `cargo` and attach to it:

```sh
podman run -dit --name cargo docker.io/library/busybox:1.37.0 sh
podman attach cargo
```

Type `echo hello`, then press ctrl-p and ctrl-q to detach. `podman ps` still shows `cargo` as `Up`.

## Copy files in and out

```sh
mkdir -p ~/beacon
echo '<h1>beacon online</h1>' > ~/beacon/status.html
podman cp ~/beacon/status.html beacon:/usr/share/nginx/html/status.html
curl -s http://localhost:8080/status.html
podman cp beacon:/etc/nginx/conf.d/default.conf ~/beacon/default.conf
podman diff beacon
podman rm -f probe beacon cargo
```

## Common pitfalls

> [!WARNING]
> - `podman logs -n` means `--names`; use `--tail` for a line count.
> - `exit` in an attached shell stops the container. Detach with ctrl-p, ctrl-q.
> - A `podman cp` path without the container name and a colon is a host path.
