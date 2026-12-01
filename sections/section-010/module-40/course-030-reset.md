# Reset Everything

`podman system reset` is not a cleanup command. It deletes all of your Podman data and puts Podman back to the state of a fresh install.

> [!WARNING]
> `podman system reset` removes every container, pod, image, network, volume and build cache of your user, running or not, used or not, and deletes the storage folder itself. Data in volumes is lost for good, and there is no undo. Never run it on a machine where other work runs, and never with `-f` from a script you have not read.

## What it does

As a rootless user, the command works on your own store under `~/.local/share/containers`. It first prints the list of everything it will remove and asks for confirmation. When you confirm, Podman stops every running container, removes everything in the list and deletes the storage folder. The next `podman` command creates a new, empty store.

`sudo podman system reset` does the same to root's store under `/var/lib/containers/storage`, which can hold the containers of system services. The two stores are separate, so a reset of one does not touch the other.

## When to use it

A reset is the last step, not the first:

- The store is broken, for example after a disk filled up or after a change to `storage.conf`, and Podman refuses to start any container.
- You switch the storage driver or the storage folder, and Podman tells you to reset.
- You want to hand over a test machine in a clean state.

For disk space, use the prune commands from the previous part. They keep running containers, named images and volumes.

## Before a reset

Save what you need first:

- Push images you built to a registry, or save them with `podman save -o image.tar <name>`.
- Copy data out of the volumes you need.
- Write down the commands or Compose files that start your containers.

## Common pitfalls

> [!WARNING]
> - A reset is not a prune. It removes running containers, named images and volumes.
> - `-f` skips the confirmation, so nothing stops a reset in a script.
> - A reset does not remove configuration files such as `~/.config/containers/registries.conf`. Check them when the problem was a setting.
