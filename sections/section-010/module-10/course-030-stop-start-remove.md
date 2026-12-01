# Stop, Start And Remove

A container has a short life cycle. `podman run` creates and starts it. It then runs until its main program ends or you stop it. A stopped container keeps its files, its settings and its logs until you remove it.

## Stop and start

`podman stop` asks the main program to end. Podman sends the stop signal (SIGTERM for most images) and waits 10 seconds. If the program is still running then, Podman kills it.

```sh
podman stop web
```

```text
web
```

Podman prints the name of each container it stopped. The container is still there:

```sh
podman ps -a --format '{{.Names}} {{.Status}}'
```

```text
web Exited (0) Less than a second ago
```

`Exited (0)` means the main program ended with exit code 0, which is success. `podman start` starts the same container again, with the same name, settings and files:

```sh
podman start web
```

```text
web
```

`podman restart web` does both steps in one command. `podman stop -t 2 web` waits only 2 seconds before it kills the program.

## Remove

`podman rm` removes a stopped container and its files and logs:

```sh
podman stop web
podman rm web
```

```text
web
web
```

`podman rm` refuses to remove a running container. `podman rm -f web` stops and removes it in one step. You can name several containers at once, for example `podman rm old-1 old-2`.

Removing a container does not remove its image. The image stays in your store, ready for the next `podman run`.

![Diagram: run creates a running container; stop moves it to exited; start moves it back to running; rm removes an exited container; rm -f removes a running one](images/container-states.svg)

The drawing shows which command moves a container from one state to the next.

You have now run a container in the background, looked inside it and removed it again. The lab that follows asks you to do the same with a web server and an old container that is in the way.

## Common pitfalls

> [!WARNING]
> - `podman rm` fails on a running container. Stop it first or use `podman rm -f`.
> - `podman stop` takes 10 seconds when the program ignores the stop signal. That is not an error.
> - `podman start` reuses the old settings. To change a port or a name, remove the container and run a new one.
