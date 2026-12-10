# Multi-Arch Manifests

The programs in an image are built for one type of processor. This type is called the architecture: `amd64` for most Intel and AMD processors, `arm64` for 64-bit ARM processors such as those in many cloud servers and newer laptops. A program built for `amd64` does not start on an `arm64` machine. Still, `podman pull docker.io/library/busybox:1.37.0` works on both, because the name points to a manifest list.

## What a manifest list is

A manifest is the small JSON document that a registry keeps for each image: it names the configuration and the layers of that image by their digests. A manifest list is a JSON document that names several manifests, one per platform. A platform is the pair of operating system and architecture, such as `linux/amd64`, sometimes with a variant such as `v8` for a version of ARM. The OCI format calls the same thing an image index, and Podman accepts both words.

You can read the manifest list of busybox without pulling anything. `skopeo inspect --raw` prints the document exactly as the registry stores it:

```sh
skopeo inspect --raw docker://docker.io/library/busybox:1.37.0
```

The output is long. It holds one entry for each platform, among them `amd64`, `arm64`, `386`, `ppc64le`, `riscv64` and `s390x`, plus extra entries with the platform `unknown/unknown` that carry build records, not programs.

![Diagram: the tag 1.0 points to a manifest list; the list has an entry for linux/amd64 and one for linux/arm64; an amd64 machine pulls the first, an arm64 machine the second](images/manifest-list.svg)

The drawing shows that a pull reads the list first and then fetches only the image that matches the machine.

## How Podman picks an image

When you pull a name that points to a manifest list, Podman picks the entry whose platform matches the machine it runs on. On an `arm64` machine, the store then holds the `arm64` image under the name. `podman pull --arch` (and `--os`, `--variant`) overrides that choice, for example to fetch an image for another machine that you then save to a file:

```sh
podman pull --arch arm64 docker.io/library/busybox:1.37.0
podman image inspect --format '{{.Architecture}}' docker.io/library/busybox:1.37.0
```

The second command prints `arm64`. You can store and save that image, but your `amd64` playground cannot run it. Pull the name again without `--arch` to get the `amd64` image back.

## Build a manifest list

Podman builds manifest lists with the `podman manifest` commands. The registry in your playground holds busybox twice, as `localhost:5000/base/busybox:amd64` and `localhost:5000/base/busybox:arm64`, each a single image for one platform. Create an empty list, then add both images to it:

```sh
podman manifest create localhost:5000/fleet/probe:1.0
podman manifest add localhost:5000/fleet/probe:1.0 docker://localhost:5000/base/busybox:amd64
podman manifest add localhost:5000/fleet/probe:1.0 docker://localhost:5000/base/busybox:arm64
```

Each command prints the ID of the list. `podman manifest add` takes the list name first and the image second. The `docker://` prefix is a transport: it tells Podman to read the image from a registry. Podman reads the platform from the configuration of each image and writes it into the list entry. `--arch`, `--os` and `--variant` override it.

The list lives in your store, so `podman images` shows `localhost:5000/fleet/probe` too. Read it with `podman manifest inspect`:

```sh
podman manifest inspect localhost:5000/fleet/probe:1.0
```

```text
{
    "schemaVersion": 2,
    "mediaType": "application/vnd.oci.image.index.v1+json",
    "manifests": [
        {
            "mediaType": "application/vnd.oci.image.manifest.v1+json",
            "size": 610,
            "digest": "sha256:66a6306db78bf2dbf3487f293aa8d6990d8e506fdffab9cc43fe422becf886e4",
            "platform": {
                "architecture": "amd64",
                "os": "linux"
            }
        },
        {
            "mediaType": "application/vnd.oci.image.manifest.v1+json",
            "size": 610,
            "digest": "sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c",
            "platform": {
                "architecture": "arm64",
                "os": "linux",
                "variant": "v8"
            }
        }
    ]
}
```

Each entry names one image by its digest and says which platform it is for. The `arm64` image declares the variant `v8` itself.

## Push the list

`podman manifest push` uploads the list. By default (`--all`), it also copies every image that the list names into the target repository, so the list never points at something missing:

```sh
podman manifest push localhost:5000/fleet/probe:1.0
```

```text
Getting image list signatures
Copying 2 images generated from 2 images in list
Copying image sha256:66a6306db78bf2dbf3487f293aa8d6990d8e506fdffab9cc43fe422becf886e4 (1/2)
...
Writing manifest list to image destination
Storing list signatures
```

This output is shortened. Without a second argument, Podman pushes to the name of the list. Ask the registry for the tag with `curl`, and say that you accept an image index:

```sh
curl -s -H 'Accept: application/vnd.oci.image.index.v1+json' http://localhost:5000/v2/fleet/probe/manifests/1.0
```

The registry answers with the same two entries. A pull of `localhost:5000/fleet/probe:1.0` on an `amd64` machine now gets the `amd64` image, and on an `arm64` machine the `arm64` image. `podman manifest rm localhost:5000/fleet/probe:1.0` removes the local list again; the registry keeps its copy.

You can now point one name at an image for each platform. You did it without building anything, because both images already existed; building an image for another architecture is a separate task.

## Common pitfalls

> [!WARNING]
> - `podman manifest add` takes the list first and the image second. `podman manifest inspect` on a name that points to a single image fails with `Treating single images as manifest lists is not implemented`.
> - A pull without `--arch` gets the image for your own machine. A saved archive then holds only that architecture.
> - `podman manifest add` and `podman manifest push` talk to registries. A registry over plain HTTP needs `insecure = true` in a drop-in file of `/etc/containers/registries.conf.d` or `--tls-verify=false` on each command.
