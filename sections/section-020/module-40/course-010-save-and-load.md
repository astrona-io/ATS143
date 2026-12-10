# Save And Load Images

A registry is the normal way to move an image, but some machines cannot reach one. A server in a closed network, a test machine without internet access or a USB stick handed to a colleague all need the image as a plain file. Podman writes an image to an archive file with `podman save` and reads it back with `podman load`. An archive file is one file, here a tar file, that holds many other files and folders.

## Write one image to a file

`podman save` reads an image from your store and writes it to the file that `-o` names. Without `-o`, it writes to standard output, so you can also send it through a pipe.

```sh
mkdir -p ~/archives
podman save -o ~/archives/busybox.tar docker.io/library/busybox:1.37.0
```

```text
Copying blob sha256:eb380aebecfca9bc8f9229d9aefcb5b08b26a21c3a8467090b1bc55309729d93
Copying config sha256:ad4f11f7c85f87c0a6d6c0fe492ad53f9cdcff6e8c88b881360c70eff701c67b
Writing manifest to image destination
```

This output comes from a test machine with an ARM processor, so the digests on your machine differ. The archive holds every layer of the image and its configuration. A layer is one tar file of files that the image adds on top of the layers below it.

The default format is `docker-archive`, which Docker can also read. Inside, the file `manifest.json` lists each image with its names:

```sh
tar -tf ~/archives/busybox.tar
tar -xOf ~/archives/busybox.tar manifest.json
```

```text
[{"Config":"ad4f11f7c85f87c0a6d6c0fe492ad53f9cdcff6e8c88b881360c70eff701c67b.json","RepoTags":["docker.io/library/busybox:1.37.0"],"Layers":["eb380aebecfca9bc8f9229d9aefcb5b08b26a21c3a8467090b1bc55309729d93.tar"]}]
```

`RepoTags` keeps the full image name, so `podman load` can give the image the same name again on the other machine.

## Write several images to one file

To move a set of images, put them all in one archive. `podman save` needs `-m` (long form `--multi-image-archive`) for that:

```sh
podman save -m -o ~/archives/two.tar docker.io/library/busybox:1.37.0 quay.io/podman/hello:latest
tar -xOf ~/archives/two.tar manifest.json
```

Now `manifest.json` holds one entry per image, each with its own `RepoTags`. The `-m` option works only with the `docker-archive` format. Podman also writes the `oci-archive` format, an archive laid out by the image rules of the Open Container Initiative (OCI), the group that sets the common image format. It holds one image only:

```sh
podman save --format oci-archive -o ~/archives/busybox-oci.tar docker.io/library/busybox:1.37.0
```

An `oci-archive` file has an `index.json` instead of a `manifest.json`, and the image name sits in an annotation called `org.opencontainers.image.ref.name`. When you try `-m` with `oci-archive`, Podman stops with `unsupported format "oci-archive" for saving multiple images (only docker-archive)`.

![Diagram: podman save reads images from the store and writes one archive file; the file is copied to another machine; podman load reads it into that machine's store](images/save-and-load.svg)

The drawing shows that the archive file is the only thing that travels; no registry takes part.

## Load an archive

On the other machine, `podman load` reads the archive with `-i` (long form `--input`) and stores every image in it. To try it on one machine, give busybox a second name, save that name, remove it and load it back:

```sh
podman tag docker.io/library/busybox:1.37.0 localhost/beacon:2.0
podman save -o ~/archives/beacon.tar localhost/beacon:2.0
podman rmi localhost/beacon:2.0
podman load -i ~/archives/beacon.tar
```

```text
Untagged: localhost/beacon:2.0
Getting image source signatures
Copying blob sha256:eb380aebecfca9bc8f9229d9aefcb5b08b26a21c3a8467090b1bc55309729d93
Copying config sha256:ad4f11f7c85f87c0a6d6c0fe492ad53f9cdcff6e8c88b881360c70eff701c67b
Writing manifest to image destination
Loaded image: localhost/beacon:2.0
```

The `Loaded image:` line names the image that came back. `podman load` also reads from standard input, so `podman load < ~/archives/beacon.tar` does the same.

## Save is not export

Podman has a second pair of commands with similar names. `podman export` writes the file system of a container, not an image, and `podman import` turns such a file into a new image. That image has one layer, no history and no settings: the command `sh` that busybox runs by default is gone. Use `podman save` and `podman load` when you want the same image back with its layers, names and settings.

You can now carry images as files in both formats. One question stays open: the busybox you saved fits only one type of processor, and the next pages show how one name serves several.

## Common pitfalls

> [!WARNING]
> - `podman save -m -o` refuses to write into an archive file that already exists, with `docker-archive doesn't support modifying existing images`. Remove the old file first or choose a new name.
> - Several images need `-m` and the `docker-archive` format. With `oci-archive`, Podman saves one image only.
> - `podman export` and `podman import` lose the layers and settings of the image. Use `podman save` and `podman load` to move an image.
