# Restart Policies

A web server that crashes at night stays down until somebody notices. By default, Podman does nothing when the main program of a container ends: the container moves to the state `Exited` and stays there. A **restart policy** is a setting of the container that tells Podman to start it again when its main program ends. This part shows the policies, how Podman applies them and what happens when the whole machine restarts.

## The four policies

You set the policy when you create the container, with the option `--restart`. Podman knows four policies:

- `no`: never restart the container. This is the default, and `never` means the same.
- `on-failure`: restart the container only when the main program ends with an exit code other than 0, which means it failed. `on-failure:3` stops after three restarts.
- `always`: restart the container whenever the main program ends, with any exit code.
- `unless-stopped`: the same as `always` while the machine runs. The difference shows after a boot, as the last section of this part explains.

Start with a program that always fails. This busybox container prints one line and ends with exit code 1, and the policy allows three restarts:

```sh
podman run -d --name probe --restart on-failure:3 docker.io/library/busybox:1.37.0 sh -c 'echo starting; exit 1'
```

Wait a few seconds, then read the restart count, the state and the exit code. The log holds one line for every start:

```sh
podman inspect --format '{{.RestartCount}} {{.State.Status}} {{.State.ExitCode}}' probe
podman logs probe
```

```text
3 exited 1
starting
starting
starting
starting
```

The program ran four times: the first start and three restarts. After the third restart, Podman gave up and left the container in the state `exited`. The field `.RestartCount` counts the restarts, and `.HostConfig.RestartPolicy.Name` holds the policy.

## Who does the restart

Podman has no daemon that watches your containers. Instead, every container has its own small monitor process, **conmon** (container monitor). conmon starts with the container, keeps its output for `podman logs` and notices when the main program ends. It then runs Podman again to record the exit code, and Podman reads the restart policy and starts the container again when the policy says so.

The next example uses `always` with nginx. The command `kill 1` inside the container ends process 1, the main program, which looks like a crash from the outside:

```sh
podman run -d --name web --restart always -p 8080:80 docker.io/library/nginx:1.30.8-alpine
podman exec web kill 1
```

Two seconds later, the container runs again and the restart count is 1:

```sh
podman inspect --format '{{.State.Status}} {{.RestartCount}}' web
```

```text
running 1
```

## A stop is not a crash

A restart policy reacts only to a main program that ends on its own. When you end the container yourself with `podman stop` or `podman kill`, Podman does not restart it, even with `always`:

```sh
podman stop web
podman ps -a --format '{{.Names}} {{.Status}}'
```

The container `web` shows `Exited (0)` and stays stopped until you run `podman start web`. This is what you want: a policy must never fight against you when you stop a service on purpose.

![Diagram: the main program of a container ends; conmon notices it; with a crash Podman reads the restart policy and starts the container again; podman stop leaves it stopped](images/restart-flow.svg)

The drawing shows the decision Podman makes each time the main program of a container ends.

## After the machine boots

conmon runs only while the machine runs. When the machine shuts down, every container stops, and nothing starts them again on its own. For that, Podman ships the systemd unit `podman-restart.service`. At boot, it runs `podman start --all --filter should-start-on-boot=true`, which starts every container with the policy `always`, and every container with `unless-stopped` that you did not stop yourself. That is the difference between the two policies.

Rootless containers belong to your user, so you turn the unit on in your own systemd user session, without `sudo`:

```sh
systemctl --user enable podman-restart.service
systemctl --user is-enabled podman-restart.service
```

```text
enabled
```

A user session normally starts only when the user logs in. In your playground, `student` has **lingering** turned on (`loginctl enable-linger student`), so systemd starts the user session at boot, and with it `podman-restart.service`. Without lingering, your containers start only at your first login.

A restart policy is a simple way to keep one container running. For a real service that must start in a fixed order with other units, systemd itself should run the container, through a Quadlet unit file; the restart policy then comes from systemd.

You now know how to keep a container running after a crash and after a boot. The open question is what stops a busy container from using up the whole machine while it runs.

## Common pitfalls

> [!WARNING]
> - `podman start` and `podman restart` do not change the policy. Set `--restart` when you create the container, or change it with `podman update --restart`.
> - `on-failure` ignores a program that ends with exit code 0. Use `always` for a service that must run all the time.
> - `podman stop` never triggers a restart. A container you stopped stays stopped.
> - A restart policy alone does not bring containers back after a boot. Enable `podman-restart.service` in your user session and make sure lingering is on.
> - Run `systemctl --user` as yourself. With `sudo`, you change the units of root, not your own.
