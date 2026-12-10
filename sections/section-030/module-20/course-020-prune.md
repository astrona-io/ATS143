# Prune Safely

A prune command removes every object of one kind that matches a rule, in one step. Each one asks before it removes anything, and `-f` (force) skips the question. Read the question: it says exactly what goes.

## Remove stopped containers

```sh
podman container prune
```

```text
WARNING! This will remove all non running containers.
Are you sure you want to continue? [y/N]
```

Type `y` and Podman prints the ID of each removed container. Running containers are never touched. To keep recent ones, add a filter: `--filter until=24h` removes only containers created more than 24 hours ago.

## Remove dangling images

```sh
podman image prune
```

```text
WARNING! This command removes all dangling images.
Are you sure you want to continue? [y/N]
```

Without options, `podman image prune` removes only images that have no name. Images with a name stay, also when no container uses them.

With `-a`, the rule changes:

```text
WARNING! This command removes all images without at least one container associated with them.
Are you sure you want to continue? [y/N]
```

`podman image prune -a` removes every image that no container uses, named or not. That includes base images you pulled for later and images you built and never ran. Use it only when you want an empty store apart from running work.

## Remove everything unused at once

`podman system prune` runs several prunes in one step:

```sh
podman system prune
```

```text
WARNING! This command removes:
	- all stopped containers
	- all networks not used by at least one container
	- all dangling images
	- all dangling build cache

Are you sure you want to continue? [y/N]
```

Volumes are not in the list, so your data stays. `--volumes` adds unused volumes to the list. `-a` replaces "all dangling images" with "all images without at least one container associated with them", the same rule as `podman image prune -a`.

To remove one image you do not need, without a rule, name it: `podman rmi docker.io/valkey/valkey:9.2.1-alpine`. That is often safer than a prune with `-a`.

![Diagram: container prune removes stopped containers; image prune removes dangling images; image prune -a also removes unused named images; system prune combines container, network and dangling image prunes](images/prune-scope.svg)

The drawing shows how far each command reaches; only the commands with `-a` reach the named images you may need.

Check the result with `podman system df` and `podman images`. The lab that follows gives you a store full of leftovers and one image you must keep.

## Common pitfalls

> [!WARNING]
> - `-a` turns a safe prune into one that removes every unused image, also the ones you need.
> - `--volumes` removes data that no container uses right now. Stop and think before you add it.
> - `-f` skips the question. Use it in scripts only after you have run the command once without it.
> - A stopped container keeps its image in use. Prune containers first, and the images they used become unused.
