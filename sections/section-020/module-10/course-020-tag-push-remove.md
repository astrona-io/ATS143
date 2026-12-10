# Tag, Push And Remove

To share an image, you push it to a registry. Podman pushes an image to the registry that its name points to, so you first give the image a name on that registry. This part uses the private registry on `localhost:5000` in your playground.

## Give an image another name

`podman tag` adds a name to an image that is already in your store. It copies nothing: both names point to the same image ID.

```sh
podman tag docker.io/library/busybox:1.37.0 localhost:5000/tools/busybox:1.37.0
podman images --filter reference='*busybox*'
```

```text
REPOSITORY                    TAG         IMAGE ID      CREATED      SIZE
localhost:5000/tools/busybox  1.37.0      ad4f11f7c85f  2 years ago  13 MB
docker.io/library/busybox     1.37.0      ad4f11f7c85f  2 years ago  13 MB
```

The two lines share the image ID `ad4f11f7c85f`. The new name starts with `localhost:5000`, the registry it belongs to. `tools/busybox` is the repository on that registry, and you can pick any path you like.

## Push the image

`podman push` uploads the image to the registry in its name:

```sh
podman push localhost:5000/tools/busybox:1.37.0
```

```text
Getting image source signatures
Copying blob sha256:eb380aebecfca9bc8f9229d9aefcb5b08b26a21c3a8467090b1bc55309729d93
Copying config sha256:ad4f11f7c85f87c0a6d6c0fe492ad53f9cdcff6e8c88b881360c70eff701c67b
Writing manifest to image destination
```

The config digest is the image ID: the registry now holds the same image. A registry answers simple HTTP requests, so you can check it with `curl`:

```sh
curl -s http://localhost:5000/v2/_catalog
curl -s http://localhost:5000/v2/tools/busybox/tags/list
```

```text
{"repositories":["tools/busybox"]}
{"name":"tools/busybox","tags":["1.37.0"]}
```

The registry in your playground uses plain HTTP, which a drop-in file in `/etc/containers/registries.conf.d` allows. For a single command against such a registry, `--tls-verify=false` does the same.

![Diagram: podman pull copies an image from quay.io or docker.io into your store; podman tag adds a localhost:5000 name; podman push uploads it to the registry on localhost:5000](images/tag-and-push.svg)

The drawing shows that `podman tag` works only in your store and `podman push` is the step that talks to the registry.

## Log in to a registry

Most registries ask for a user name and a password before they accept a push. `podman login` asks for both and saves a token:

```sh
podman login quay.io
```

After `Login Succeeded!`, Podman sends the saved credentials with every pull and push to that registry. A rootless user keeps them in `${XDG_RUNTIME_DIR}/containers/auth.json`, a temporary folder that is emptied when the machine restarts. `podman logout quay.io` removes them at once. The registry in your playground needs no login.

## Remove names and images

`podman rmi` removes a name. When the image has other names, only that name goes:

```sh
podman rmi localhost:5000/tools/busybox:1.37.0
```

```text
Untagged: localhost:5000/tools/busybox:1.37.0
```

`Untagged` means the name is gone, and the image stays under `docker.io/library/busybox:1.37.0`. When you remove the last name of an image, Podman also deletes the image and prints `Deleted:` with its ID. The copy in the registry is not touched: pull it back at any time.

```sh
podman pull localhost:5000/tools/busybox:1.37.0
```

`podman rmi` refuses an image while a container, even a stopped one, uses it. Remove the container first, or use `podman rmi -f`, which removes the containers too.

## Common pitfalls

> [!WARNING]
> - `podman push` sends the image to the registry in its name. Tag it with the target registry first, or you push to `docker.io`.
> - A registry with plain HTTP fails with an error about `http: server gave HTTP response to HTTPS client`. Mark it `insecure = true` in a drop-in file or pass `--tls-verify=false`.
> - `podman rmi` with an image ID removes every name of that image. Use the name to remove one name only.
