# Summary

`podman system df` shows how many images, containers and volumes you have, how many are in use, how much space they take and how much you can reclaim. `-v` lists every object with its size. Stopped containers and dangling images, which show as `<none>`, are leftovers. Unused images with a name and unused volumes may still be needed.

`podman container prune` removes stopped containers. `podman image prune` removes dangling images only. `podman image prune -a` removes every image that no container uses, including named images you may need. `podman system prune` removes stopped containers, unused networks, dangling images and dangling build cache in one step; `--volumes` adds unused volumes and `-a` adds unused images. Each prune asks before it removes anything, and `-f` skips the question. `podman rmi <name>` removes one image you chose.

`podman system reset` deletes everything in your store, including running containers, named images and volumes, and deletes the storage folder. Use it only for a broken store or a storage change, and save what you need first.

Key facts to remember:

- Without `-a`, prune commands keep every image that has a name.
- Volumes are pruned only with `podman volume prune` or `--volumes`.
- Running containers and the images they use are never pruned.
- A reset is not a cleanup command.

<!-- astrona:playground:destroy -->
