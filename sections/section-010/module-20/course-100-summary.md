# Summary

A fully qualified image name has a registry, a repository and a tag, such as `docker.io/library/nginx:1.30.8-alpine`. Without a tag Podman uses `latest`. A digest after `@` names one exact image and never moves, while a tag can be moved to a new image.

A short name has no registry. Podman first looks for a matching image in your store, then for an alias in the drop-in files of `/etc/containers/registries.conf.d`, and last uses the search list `unqualified-search-registries` in `/etc/containers/registries.conf`. With `short-name-mode = "enforcing"` and more than one search registry, Podman asks you to choose in a terminal and refuses without one. `~/.config/containers/registries.conf` replaces the main file for one user.

`podman pull` stores an image, and `podman images` lists your images. `podman tag` adds a name to an image without copying it. `podman push` uploads an image to the registry in its name, after `podman login` when the registry needs it. `podman rmi` removes one name; when the last name goes, the image is deleted too.

Key facts to remember:

- Use fully qualified names in scripts and files.
- Tag an image with the target registry before you push it.
- `podman tag` copies nothing; the names share one image ID.
- A registry over plain HTTP needs `insecure = true` or `--tls-verify=false`.

<!-- astrona:playground:destroy -->
