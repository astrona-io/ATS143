# Summary

An image can travel without a registry. `podman save` writes one or more images from your store to an archive file, and `podman load` reads that file into the store of another machine with the same names. The default format `docker-archive` keeps the names in `manifest.json` and holds several images with `-m`. The `oci-archive` format follows the OCI image rules and holds one image. `podman export` is different: it writes only the file system of a container, and `podman import` turns that into an image without layers, history or settings.

Images are built for one architecture, such as `amd64` or `arm64`. A manifest list, which OCI calls an image index, lets one name point to an image for each platform. A pull reads the list and fetches the entry that matches the machine, unless `--arch` asks for another one. `skopeo inspect --raw` shows the list without pulling it.

`podman manifest create` makes an empty list in your store, and `podman manifest add` adds one image to it with its platform. `podman manifest inspect` prints the entries. `podman manifest push` uploads the list and, by default, every image it names. `podman manifest rm` removes only the local list.

Key facts to remember:

- Use `podman save -m` with `docker-archive` for several images in one file.
- `podman save` keeps layers, names and settings; `podman export` does not.
- A manifest list names one image per platform by digest.
- `podman manifest add` takes the list first, then the image.

<!-- astrona:playground:destroy -->
