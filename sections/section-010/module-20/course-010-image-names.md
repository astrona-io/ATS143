# Image Names And Short Names

An image name tells Podman two things: where to download the image from, and which version to take. When the name is complete, Podman has nothing to guess. When it is short, Podman must decide which registry to ask, and a wrong guess can give you an image from somebody else.

## The parts of an image name

Take the full name of the nginx image used in this course:

```text
docker.io/library/nginx:1.30.8-alpine
```

It has three parts:

- **Registry**: `docker.io`, the server that stores the image. Other public registries are `quay.io`, `ghcr.io` and `registry.fedoraproject.org`. A registry can also run on your own machine, such as `localhost:5000`.
- **Repository**: `library/nginx`, the path of the image on that registry. The part before the slash is often a user or an organization; `library` holds the official images on Docker Hub.
- **Tag**: `1.30.8-alpine`, the version. Without a tag, Podman uses `latest`.

A name that has all of these parts is a **fully qualified** name. A tag can move: the owner can push a new image under the same tag. A **digest** names one exact image and never moves. You add it after an `@`:

```text
docker.io/library/nginx:1.30.8-alpine@sha256:8eb04fe3b385090e9aa02961f77398ad09b6bf33ab07f6669a5bb7acce22c0d3
```

![Diagram: the name docker.io/library/nginx:1.30.8-alpine split into registry, repository and tag, with an optional digest after @](images/image-name.svg)

The drawing shows each part; only the registry and the repository are needed to find the image.

## Pull and list images

`podman pull` downloads an image into your store. With a fully qualified name, Podman goes straight to that registry:

```sh
podman pull docker.io/library/busybox:1.37.0
```

```text
Trying to pull docker.io/library/busybox:1.37.0...
Getting image source signatures
Copying blob sha256:af820adcc158da1182aefa4259d1eb0a2e72416663faf00f6700f5415111974e
Copying config sha256:ad4f11f7c85f87c0a6d6c0fe492ad53f9cdcff6e8c88b881360c70eff701c67b
Writing manifest to image destination
ad4f11f7c85f87c0a6d6c0fe492ad53f9cdcff6e8c88b881360c70eff701c67b
```

The blob is a layer of files; the config holds the settings of the image. The last line is the image ID. The digests on your machine can differ, because each processor type has its own variant of the image.

`podman images` lists the images in your store:

```sh
podman images docker.io/library/busybox
```

```text
REPOSITORY                 TAG         IMAGE ID      CREATED      SIZE
docker.io/library/busybox  1.37.0      ad4f11f7c85f  2 years ago  13 MB
```

The `IMAGE ID` column shows the first 12 characters of the ID. `podman images --digests` adds the digest column.

## Short names

You can also write `podman pull busybox` or `podman run nginx:1.30.8-alpine`. A name without a registry is a **short name**, and Podman resolves it in this order:

1. **Your store.** If an image with that name is already stored, Podman uses it. `nginx:1.30.8-alpine` matches `docker.io/library/nginx:1.30.8-alpine` in your store.
2. **Aliases.** A table of short names maps each one to a full name, for example `busybox` to `docker.io/library/busybox`. Fedora ships many aliases in `/etc/containers/registries.conf.d/000-shortnames.conf`.
3. **Search registries.** Otherwise Podman uses the list `unqualified-search-registries` in `/etc/containers/registries.conf`. On Fedora it holds `registry.fedoraproject.org`, `registry.access.redhat.com` and `docker.io`.

With more than one search registry, the setting `short-name-mode` decides what happens. Fedora uses `enforcing`: in a terminal, Podman asks you to pick the registry from a list and remembers your choice as an alias in `~/.cache/containers/short-name-aliases.conf`. Without a terminal, for example in a script, Podman refuses:

```text
Error: short-name resolution enforced but cannot prompt without a TTY
```

The mode `permissive` tries the registries in order without asking, and `disabled` turns the check off.

## Where the configuration lives

Podman reads registry settings from these places:

- `/etc/containers/registries.conf`: the main file, with the search list and `short-name-mode`.
- `/etc/containers/registries.conf.d/*.conf`: drop-in files, read in name order after the main file. Fedora puts the aliases here, and you can add your own files.
- `~/.config/containers/registries.conf`: a file of your own. When it exists, Podman uses it instead of the main file in `/etc`.

The same files also describe single registries with `[[registry]]` tables, for example a registry that must be reached over plain HTTP:

```toml
[[registry]]
location = "localhost:5000"
insecure = true
```

Your playground has this table in `/etc/containers/registries.conf.d/50-lab-registry.conf`. Read the search list that Podman uses:

```sh
podman info --format '{{range index .Registries "search"}}{{.}}{{"\n"}}{{end}}'
```

## Common pitfalls

> [!WARNING]
> - A short name in a script fails with `cannot prompt without a TTY`. Use fully qualified names in scripts and files.
> - The same short name can exist on two registries with different content. A full name makes sure you get the image you meant.
> - A tag such as `latest` can point to a new image tomorrow. Use a fixed tag, or a digest, when the exact image matters.
> - `~/.config/containers/registries.conf` replaces the whole main file. Copy the settings you still need into it.
