# Look Inside A Container

A container in the background prints nothing to your terminal. To find out what it does, you read its logs, run commands inside it and read its settings. None of these commands changes the container.

The examples use the container `web` from the previous part. Start it again if you removed it:

```sh
podman run -d --name web -p 8080:80 docker.io/library/nginx:1.30.8-alpine
```

## Read the logs

Everything the program in the container writes to its output is saved. `podman logs` prints it:

```sh
podman logs web
```

```text
/docker-entrypoint.sh: /docker-entrypoint.d/ is not empty, will attempt to perform configuration
...
/docker-entrypoint.sh: Configuration complete; ready for start up
... [notice] 1#1: nginx/1.30.8
...
```

The output is shortened. Each request to the web server adds a line. Two options help with long logs:

- `podman logs --tail 5 web` prints only the last five lines.
- `podman logs -f web` follows the log and prints new lines as they arrive. Press Ctrl+C to stop following; the container keeps running.

Logs stay after the container stops, until you remove it. That helps when a container ended with an error.

## Run a command inside the container

`podman exec` runs one more program inside a running container. Ask nginx for its version:

```sh
podman exec web nginx -v
```

```text
nginx version: nginx/1.30.8
```

`podman exec` can also change files inside the container. This writes a small page into the folder that nginx serves:

```sh
podman exec web sh -c 'echo ready > /usr/share/nginx/html/health.txt'
curl -s http://localhost:8080/health.txt
```

```text
ready
```

`sh -c '...'` runs the whole quoted text inside the container, so the `>` writes to a file in the container, not on your host. For a shell inside the container, use `podman exec -it web sh` and type `exit` when you are done. Leaving that shell does not stop the container, because the shell is not the main program.

## Inspect the settings

`podman inspect` prints every setting and the current state of a container as JSON. The full report is long, so pick single fields with `--format`:

```sh
podman inspect --format '{{.State.Status}} {{.Config.Image}}' web
```

```text
running docker.io/library/nginx:1.30.8-alpine
```

```sh
podman inspect --format '{{.NetworkSettings.Ports}}' web
```

```text
map[80/tcp:[{0.0.0.0 8080}]]
```

Useful fields are `.Id` (the full container ID), `.Image` (the ID of the image it runs from), `.State.Status`, `.State.StartedAt` and `.HostConfig.PortBindings`. The field names are case-sensitive.

## Watch processes and resources

`podman top` lists the processes inside a container, much like `ps` on the host:

```sh
podman top web
```

```text
USER   PID  PPID  ...  COMMAND
root   1    0     ...  nginx: master process nginx -g daemon off;
nginx  25   1     ...  nginx: worker process
...
```

The output is shortened: the columns `%CPU`, `ELAPSED`, `TTY` and `TIME` are left out, and nginx starts one worker process per CPU. Process 1 is the main program of the container. When it ends, the container stops.

`podman stats` shows CPU, memory, network and disk use for running containers and updates every few seconds. `--no-stream` prints one report and returns:

```sh
podman stats --no-stream web
```

The columns are `ID`, `NAME`, `CPU %`, `MEM USAGE / LIMIT`, `MEM %`, `NET IO`, `BLOCK IO`, `PIDS`, `CPU TIME` and `AVG CPU %`.

![Diagram: logs, exec, inspect, top and stats each look at a different side of the running container web](images/look-inside.svg)

Each command in the drawing answers a different question about the same running container.

## Common pitfalls

> [!WARNING]
> - `podman exec` works only on a running container. Start a stopped container first.
> - `nginx -v` writes its version to standard error, not standard output. To save it in a file, use `2>` or `2>&1`.
> - `podman exec web echo ready > file` writes `file` on your host. Wrap the command in `sh -c '...'` to redirect inside the container.
> - Changes made with `podman exec` live in the container only. They are lost when you remove it.
