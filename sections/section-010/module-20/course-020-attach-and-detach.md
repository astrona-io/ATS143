# Attach And Detach

`podman exec` starts a new program next to the main program of a container. Sometimes you need the main program itself: the shell that the container started, or the server whose output you want to watch live. `podman attach` connects your terminal to that main program, and the detach keys let you leave it again while it keeps running.

## What attach connects

Every container has one main program, the process that `podman run` started. The container lives as long as this program runs. conmon, the monitor program that Podman starts next to each container, holds the three standard streams of the main program: standard input (what the program reads), standard output and standard error (what it writes).

`podman attach` connects your terminal to those streams. What you type goes to the standard input of the main program, and what it writes appears on your screen. Nothing new starts in the container, which is the big difference to `podman exec`.

![Diagram: podman attach connects the terminal to the main program through conmon, while podman exec starts a second program](images/attach-exec.svg)

The drawing shows that `podman exec` adds a program to the container, while `podman attach` reaches the program that is already there.

## Attach to a shell and leave it running

A shell as the main program needs two things to be useful: `-i` (`--interactive`) keeps its standard input open, and `-t` (`--tty`) gives it a terminal, so it shows a prompt. Add `-d` to start it in the background. Start a busybox shell named `cargo` this way:

```sh
podman run -dit --name cargo docker.io/library/busybox:1.37.0 sh
podman attach cargo
```

Your terminal is now connected to the shell of `cargo`. Press Enter to see its prompt, then type a command:

```text
/ # echo hello from cargo
hello from cargo
```

To leave without stopping the shell, press the **detach keys**: hold Ctrl and press `p`, then hold Ctrl and press `q`. Podman writes this sequence as `ctrl-p,ctrl-q`. conmon disconnects your terminal, and you are back in the shell of your own machine. Check that the container still runs:

```sh
podman ps --format '{{.Names}} {{.Status}}'
```

```text
cargo Up 2 minutes
```

The container is still `Up`. Typing `exit` in the attached shell would have ended the main program, and with it the container. The same detach keys work in a container you start in the foreground with `podman run -it`: they turn it into a container that runs in the background.

## Choose other detach keys

`ctrl-p` is also a common shortcut in shells: it shows the previous command. While you are attached, Podman waits after `ctrl-p` to see whether `ctrl-q` follows, so the shortcut feels broken. `--detach-keys` sets another sequence for one attach. It takes one or more `ctrl-<key>` values, separated by commas:

```sh
podman attach --detach-keys ctrl-x cargo
```

Now `ctrl-x` detaches, and `ctrl-p` reaches the shell again. `podman run` and `podman exec` accept the same `--detach-keys` option.

With detach under control, one key remains that often surprises people: Ctrl+C.

## Ctrl+C and the main program

Ctrl+C sends an interrupt to whatever runs in your terminal. When you are attached, that is the main program of the container. In the `cargo` shell, Ctrl+C only cancels the line you are typing. A server is different. Start nginx in the foreground, without `-d`:

```sh
podman run --name beacon -p 8080:80 docker.io/library/nginx:1.30.8-alpine
```

The nginx log lines fill your terminal, and the prompt does not come back. When you press Ctrl+C now, Podman passes the interrupt signal to nginx, nginx exits, and the container stops. `podman ps -a` shows `beacon` with the status `Exited`. To watch a running server without this risk, use `podman logs -f`: Ctrl+C then stops only `podman logs`, never the server.

Remove both containers when you are done with them:

```sh
podman rm -f cargo beacon
```

You now know how to reach the main program of a container and how to leave it running. Attach and exec both work while the container runs and only move text. Files are a different matter, and the next question is how to move them between the host and a container, even one that has stopped.

## Common pitfalls

> [!WARNING]
> - `exit` or Ctrl+D in an attached shell ends the main program, and the container stops. Use the detach keys.
> - A shell started without `-it` exits at once, so there is nothing to attach to. Start it with `podman run -dit`.
> - Ctrl+C in a terminal attached to a server stops the server. Watch it with `podman logs -f` instead.
> - `ctrl-p` seems to do nothing while you are attached. Podman waits for `ctrl-q`; choose other keys with `--detach-keys`.
