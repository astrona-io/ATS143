---
learning_objectives:
- Move images as archive files and publish one image name for two platforms
---
# Playground Guide: Save, Load And Multi-Arch Manifests

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. Podman is installed, the images `quay.io/podman/hello:latest` and `docker.io/library/busybox:1.37.0` are in your store, and a registry runs on `localhost:5000`. The registry holds busybox as `base/busybox:amd64` and `base/busybox:arm64`, one image for each platform. Keep this shell open while you work through the pages of the module.

## Save and look inside an archive

```sh
mkdir -p ~/archives
podman save -o ~/archives/busybox.tar docker.io/library/busybox:1.37.0
tar -tf ~/archives/busybox.tar
tar -xOf ~/archives/busybox.tar manifest.json
podman save -m -o ~/archives/two.tar docker.io/library/busybox:1.37.0 quay.io/podman/hello:latest
tar -xOf ~/archives/two.tar manifest.json
podman save --format oci-archive -o ~/archives/busybox-oci.tar docker.io/library/busybox:1.37.0
tar -xOf ~/archives/busybox-oci.tar index.json
```

## Load an image back

The `beacon` image is a second name for busybox that you save, remove and load again.

```sh
podman tag docker.io/library/busybox:1.37.0 localhost/beacon:2.0
podman save -o ~/archives/beacon.tar localhost/beacon:2.0
podman rmi localhost/beacon:2.0
podman load -i ~/archives/beacon.tar
podman images localhost/beacon
```

## Build and push a manifest list

```sh
podman manifest create localhost:5000/fleet/probe:1.0
podman manifest add localhost:5000/fleet/probe:1.0 docker://localhost:5000/base/busybox:amd64
podman manifest add localhost:5000/fleet/probe:1.0 docker://localhost:5000/base/busybox:arm64
podman manifest inspect localhost:5000/fleet/probe:1.0
podman manifest push localhost:5000/fleet/probe:1.0
curl -s -H 'Accept: application/vnd.oci.image.index.v1+json' http://localhost:5000/v2/fleet/probe/manifests/1.0
podman manifest rm localhost:5000/fleet/probe:1.0
```

## Pull one platform from the list

```sh
podman pull localhost:5000/fleet/probe:1.0
podman image inspect --format '{{.Architecture}}' localhost:5000/fleet/probe:1.0
podman pull --arch arm64 localhost:5000/fleet/probe:1.0
podman image inspect --format '{{.Architecture}}' localhost:5000/fleet/probe:1.0
```

The first pull stores the `amd64` image, because the playground has an `amd64` processor. The second pull replaces it with the `arm64` image, which this machine stores but cannot run.

## Common pitfalls

> [!WARNING]
> - `podman save -m -o` does not write into an archive file that already exists. Remove the old file first.
> - `podman manifest add` takes the list first and the image second.
> - The list stays in your store until `podman manifest push` uploads it.
