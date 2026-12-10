# Where The Space Goes

Before you remove anything, find out what uses the space. `podman system df` sums up your store by object type:

```sh
podman system df
```

```text
TYPE           TOTAL       ACTIVE      SIZE        RECLAIMABLE
Images         ...
Containers     ...
Local Volumes  ...
```

The numbers are left out, because they depend on what is in your store. The columns mean:

- `TOTAL`: how many objects of that type exist.
- `ACTIVE`: how many are in use. An image is active when a container uses it; a container is active when it runs.
- `SIZE`: the disk space all of them use.
- `RECLAIMABLE`: the space you get back by removing the objects that are not active, with the share of the size in brackets.

`podman system df -v` lists every image, container and volume on its own line, with its size, so you can see which ones are large.

## Kinds of leftovers

Not every unused object is waste. Tell these apart before you clean up:

- **Stopped containers.** A container that ended keeps its writable layer and its logs. `podman ps -a --filter status=exited` lists them. Many are leftovers; some you may want to start again.
- **Dangling images.** When you build or pull an image under a name that already exists, the name moves to the new image. The old image keeps no name at all and shows as `<none>` in `podman images`. Nothing can refer to it by name any more. `podman images --filter dangling=true` lists them, and they are almost always safe to remove.
- **Unused images.** An image with a name that no container uses. It is not waste: it may be the base image you start next week, or a copy you keep on purpose. Removing it means a download, or a lost image when it exists nowhere else.
- **Unused volumes and networks.** A volume holds data that should outlive a container, such as a database. A volume no container uses may still hold data you need.

![Diagram: stopped containers and dangling images are safe to remove; unused images and volumes may still be needed; running containers and the images they use are in use and never pruned](images/leftovers.svg)

The drawing sorts the objects from safe to remove to keep: prune commands without `-a` stay in the safe group.

## Common pitfalls

> [!WARNING]
> - `RECLAIMABLE` counts unused images too. Freeing all of it means removing images you may still need.
> - An image under the name `<none>` is not always waste: during a build, intermediate images can show up the same way. Prune when no build is running.
> - The report covers your own rootless store only. `sudo podman system df` reports root's store.
