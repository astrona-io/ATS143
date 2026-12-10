# Logs And Exec In Depth

A container that runs for days writes thousands of log lines. When something goes wrong, you need the few lines from the last ten minutes, not all of them. In the same way, a quick command inside a container often has to run as a certain user or in a certain folder. This part shows the options of `podman logs` and `podman exec` that do this work.

The examples use a small busybox container, `probe`, that writes five lines and then waits. Start it now:

```sh
podman run -d --name probe docker.io/library/busybox:1.37.0 \
  sh -c 'echo "INFO probe started"; echo "ERROR sensor 7 offline"; echo "INFO retry"; echo "ERROR sensor 9 offline"; echo "INFO waiting"; sleep 3600'
```

## Where the logs live

conmon, the small monitor program that Podman starts next to each container, reads everything the main program writes to its standard output and standard error. conmon hands each line to a **log driver**, the part that stores the lines. On Fedora the default log driver is `journald`, which stores the lines in the systemd journal. Another common driver is `k8s-file`, which writes a plain file next to the container. Read the driver of a container with `podman inspect`:

```sh
podman inspect --format '{{.HostConfig.LogConfig.Type}}' probe
```

```text
journald
```

You never need to read the journal yourself: `podman logs` reads the lines back from the driver for you. The lines stay until you remove the container, so `podman logs` also works on a stopped container.

## Pick the lines you need

`-t` (`--timestamps`) puts the time of each line in front of it. That shows when something happened:

```sh
podman logs -t probe
```

```text
2026-12-10T08:22:26.944577000+01:00 INFO probe started
2026-12-10T08:22:26.944913000+01:00 ERROR sensor 7 offline
...
```

The output is shortened, and your times differ. `--tail 2` prints only the last two lines. `--since` and `--until` limit the lines by time. Both take a duration such as `10m` or `1h30m`, counted back from now, or a date and time such as `2026-12-10T08:00:00`:

```sh
podman logs --tail 2 probe
podman logs --since 10m --until 1s probe
```

The first command prints `ERROR sensor 9 offline` and `INFO waiting`. The second prints every line written between ten minutes ago and one second ago. Podman has no option that searches the text of the lines, so you pass the output to `grep`. The `2>&1` sends the lines the program wrote to standard error through the same pipe:

```sh
podman logs probe 2>&1 | grep ERROR
```

```text
ERROR sensor 7 offline
ERROR sensor 9 offline
```

With the log lines under control, the next step is to act inside the container.

## Choose the user, folder and variables for exec

`podman exec` runs a command as the user the image names, usually `root` inside the container. Three options change how the command runs:

- `-u` (`--user`) sets the user, and optionally the group, for example `-u nginx` or `-u 101:101`.
- `-w` (`--workdir`) sets the working folder inside the container.
- `-e` (`--env`) sets an environment variable for this one command, for example `-e GREETING=hello`.

Start an nginx container named `beacon` and use all three at once:

```sh
podman run -d --name beacon docker.io/library/nginx:1.30.8-alpine
podman exec -u nginx -w /tmp -e GREETING=hello beacon sh -c 'echo $GREETING > note.txt; pwd; id'
```

```text
/tmp
uid=101(nginx) gid=101(nginx) groups=101(nginx)
```

The single quotes keep `$GREETING` away from your own shell, so the shell inside the container fills it in. `note.txt` is a relative path, so it lands in `/tmp`, the working folder you chose. `podman exec beacon stat -c '%U %n' /tmp/note.txt` prints `nginx /tmp/note.txt`: the file belongs to `nginx`. For an interactive shell as that user, add `-it`: `podman exec -it -u nginx beacon sh`.

## Read the exit code

`podman exec` returns the exit code of the command it ran, so scripts can test it. Podman uses three codes of its own:

- `125`: Podman itself failed, for example because the container is not running.
- `126`: the command exists but cannot be run, for example because it is not executable.
- `127`: the command does not exist in the container.

```sh
podman exec beacon false; echo "exit code: $?"
podman exec beacon nosuchcommand; echo "exit code: $?"
```

The first line prints `exit code: 1`, the code of `false`. The second prints an error that the executable file `nosuchcommand` is not found, then `exit code: 127`.

You can now pick the exact log lines you need and run commands inside a container under the user, folder and variables you choose. Both commands start new work next to the main program. The open question is how to reach the main program itself, which is the job of `podman attach`.

## Common pitfalls

> [!WARNING]
> - `podman logs -n` does not limit the number of lines: `-n` is short for `--names`. Use `--tail`.
> - `podman logs probe | grep ERROR` misses lines that the program wrote to standard error. Add `2>&1` before the pipe.
> - `podman exec` on a stopped container fails with exit code 125 and `container state improper`. Start it first.
> - A double-quoted `"echo $GREETING"` is filled in by your own shell before Podman sees it. Use single quotes.
