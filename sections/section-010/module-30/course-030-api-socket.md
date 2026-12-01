# The Docker-Compatible API Socket

Some tools do not run the `docker` command. They talk to the Docker engine directly, through its API on a socket file. Examples are `docker-compose`, the Docker command line on another machine, IDE plugins and test frameworks such as Testcontainers. Podman offers the same API, so these tools work with Podman once the socket is on.

## Turn on the socket

Podman has no daemon, so nothing listens on a socket by default. systemd can listen for you: the unit `podman.socket` creates the socket file, and when a tool connects, systemd starts `podman system service` to answer and stops it again when it is idle. As a normal user, turn on your own socket in your user session:

```sh
systemctl --user enable --now podman.socket
systemctl --user is-active podman.socket
```

```text
active
```

`enable` starts the socket at every login, and `--now` also starts it at once. The unit file shows where the socket file lives:

```sh
systemctl --user cat podman.socket
```

```text
# /usr/lib/systemd/user/podman.socket
[Unit]
Description=Podman API Socket
Documentation=man:podman-system-service(1)

[Socket]
ListenStream=%t/podman/podman.sock
SocketMode=0660

[Install]
WantedBy=sockets.target
```

`%t` is your runtime folder, `$XDG_RUNTIME_DIR`, which is `/run/user/<your user ID>`. So the socket of `student` is `/run/user/<uid>/podman/podman.sock`. Root has its own socket, `/run/podman/podman.sock`, from `sudo systemctl enable --now podman.socket`; it serves root's store.

## Talk to the API

The API speaks HTTP over the socket file. `curl` can send a request to it. `/_ping` answers `OK` when the service is ready:

```sh
curl -s --unix-socket "$XDG_RUNTIME_DIR/podman/podman.sock" http://d/_ping
```

```text
OK
```

The host name in the URL (`d` here) does not matter, because `--unix-socket` already says where to connect. `/version` answers with the engine version in JSON:

```sh
curl -s --unix-socket "$XDG_RUNTIME_DIR/podman/podman.sock" http://d/version
```

```text
{"Platform":{"Name":"linux/arm64/fedora-44"},"Components":[{"Name":"Podman Engine","Version":"6.1.0",...
```

The output is shortened, and it comes from a Podman machine on a Mac. On your playground the platform is `linux/amd64` and the version is 6.1.3.

## Point Docker tools at the socket

Docker tools read the address of the engine from the variable `DOCKER_HOST`. Set it to your Podman socket:

```sh
export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock"
```

From now on, a Docker tool in this shell, such as `docker-compose` or the `docker` command line, sends its requests to Podman. The containers it creates are ordinary rootless Podman containers in your store. Add the line to `~/.bashrc` to keep it.

![Diagram: a Docker tool reads DOCKER_HOST, connects to the socket file podman.sock, systemd starts podman system service on demand, and the service manages containers in your store](images/api-socket.svg)

The drawing shows that no service runs until a tool connects: systemd holds the socket and starts Podman only on demand.

## Common pitfalls

> [!WARNING]
> - `systemctl --user` needs your own user session. Run it as yourself, not with `sudo`.
> - `systemctl --user start` without `enable` lasts only until the next restart.
> - The user socket and the root socket serve different stores. A tool that uses `/run/podman/podman.sock` sees root's containers, not yours.
> - Without a lingering session, your user services stop when you log out. `loginctl enable-linger` keeps them running.
