---
learning_objectives:
- Read the configuration, digests and layers of an image with podman image inspect
- Read the build steps of an image with podman history
- Read an image on a registry with skopeo inspect and skopeo list-tags, without pulling it
---
# Playground Guide: Look Inside An Image

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. Podman and skopeo are installed, and the images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in your store. A registry on `localhost:5000` speaks plain HTTP and holds `localhost:5000/tools/probe:2.1`, which is not in your store. Keep this shell open while you work through the pages of the module.

## Inspect an image in your store

```sh
podman image inspect docker.io/library/busybox:1.37.0
podman image inspect --format '{{.Id}}' docker.io/library/busybox:1.37.0
podman image inspect --format '{{.Architecture}}/{{.Os}} {{.Size}}' docker.io/library/busybox:1.37.0
podman image inspect --format 'Entrypoint={{.Config.Entrypoint}} Cmd={{.Config.Cmd}} User={{.Config.User}} WorkingDir={{.Config.WorkingDir}}' docker.io/library/nginx:1.30.8-alpine
podman image inspect --format '{{.Config.ExposedPorts}} {{.Config.StopSignal}}' docker.io/library/nginx:1.30.8-alpine
podman image inspect --format '{{json .Config.Labels}}' docker.io/library/nginx:1.30.8-alpine
podman image inspect --format '{{len .RootFS.Layers}}' docker.io/library/nginx:1.30.8-alpine
```

The last command prints the number of layers of the nginx image.

## Read the build steps

```sh
podman history docker.io/library/nginx:1.30.8-alpine
podman history --no-trunc docker.io/library/busybox:1.37.0
```

Count the lines with a size other than `0B` in the nginx history and compare the number with the layer count.

## Read an image without pulling it

```sh
skopeo inspect --tls-verify=false docker://localhost:5000/tools/probe:2.1
skopeo inspect --tls-verify=false --format '{{.Digest}}' docker://localhost:5000/tools/probe:2.1
skopeo inspect --tls-verify=false --format '{{index .Labels "io.astrona.owner"}}' docker://localhost:5000/tools/probe:2.1
skopeo inspect --tls-verify=false --config --format '{{.Config.Cmd}}' docker://localhost:5000/tools/probe:2.1
skopeo inspect --tls-verify=false --raw docker://localhost:5000/tools/probe:2.1
skopeo list-tags --tls-verify=false docker://localhost:5000/tools/probe
podman images localhost:5000/tools/probe
```

The last command prints only the header line: skopeo stored nothing.

## Compare with a pull

Pull the image, compare the digest with the one skopeo printed, and remove it again:

```sh
podman pull localhost:5000/tools/probe:2.1
podman image inspect --format '{{.Digest}}' localhost:5000/tools/probe:2.1
podman rmi localhost:5000/tools/probe:2.1
```

## Common pitfalls

> [!WARNING]
> - Field names in `--format` are case sensitive: `{{.Config.Cmd}}`, not `{{.config.cmd}}`.
> - Skopeo needs `docker://` before an image on a registry.
> - Label names with dots need `{{index .Labels "name.with.dots"}}`.
> - Keep `--tls-verify=false` for your own plain HTTP registries; never use it against a public registry.
