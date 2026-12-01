---
learning_objectives:
- Resolve image names and move images between your store and a registry
---
# Playground Guide: Images And Registries

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. Podman is installed, the images `quay.io/podman/hello:latest` and `docker.io/library/busybox:1.37.0` are in your store, and a registry runs on `localhost:5000`. Keep this shell open while you work through the pages of the module.

## Read the registry settings

```sh
grep -v '^#' /etc/containers/registries.conf | grep -v '^$'
ls /etc/containers/registries.conf.d/
grep -m3 busybox /etc/containers/registries.conf.d/000-shortnames.conf
cat /etc/containers/registries.conf.d/50-lab-registry.conf
podman info --format '{{range index .Registries "search"}}{{.}}{{"\n"}}{{end}}'
```

## List images and use names

```sh
podman images
podman images --digests
podman run --rm busybox:1.37.0 echo short name found in the store
```

## Tag, push and pull back

```sh
podman tag docker.io/library/busybox:1.37.0 localhost:5000/tools/busybox:1.37.0
podman push localhost:5000/tools/busybox:1.37.0
curl -s http://localhost:5000/v2/_catalog
curl -s http://localhost:5000/v2/tools/busybox/tags/list
podman rmi localhost:5000/tools/busybox:1.37.0
podman pull localhost:5000/tools/busybox:1.37.0
podman images
```

## Common pitfalls

> [!WARNING]
> - Tag an image with the target registry before you push it.
> - `podman rmi` with an image ID removes every name of the image.
> - Scripts need fully qualified names; a short name cannot prompt without a terminal.
