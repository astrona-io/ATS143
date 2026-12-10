# Image Inspect And History

You start a container from an image and it does something you did not expect. It runs a different command, or it listens on a port you did not know about. Before you guess, ask the image. Podman stores the full description of every image in your store, and two commands read it: `podman image inspect` and `podman history`.

## Read the whole description

An image has two kinds of content. The layers are compressed archives of files; stacked on top of each other they form the file system of the container. The image configuration is a small JSON document that holds everything else: the default command, the environment variables, the user, the exposed ports and the labels. `podman image inspect` prints the configuration together with the facts Podman keeps about the image in your store.

Run it on the busybox image:

```sh
podman image inspect docker.io/library/busybox:1.37.0
```

The output is a JSON list with one entry per image. This is the start of it, shortened, from a Mac whose Podman machine is `arm64`:

```text
[
     {
          "Id": "ad4f11f7c85f87c0a6d6c0fe492ad53f9cdcff6e8c88b881360c70eff701c67b",
          "Digest": "sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c",
          "RepoTags": [
               "docker.io/library/busybox:1.37.0"
          ],
          "RepoDigests": [
               "docker.io/library/busybox@sha256:a7dbc319b1438115a207e11930dc4bb3e643dcb3ec0bdd694bb36cd8fad289ec",
               "docker.io/library/busybox@sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c"
          ],
          "Created": "2024-09-26T21:31:42Z",
          "Config": {
               "Env": [
                    "PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
               ],
               "Cmd": [
                    "sh"
               ]
          },
          "Architecture": "arm64",
          "Os": "linux",
          "Size": 30403979,
```

Your playground runs on `amd64`, so its `Digest`, `Architecture` and `Size` differ. The top fields describe the image as a whole:

- `Id` is the image ID, the SHA-256 hash of the image configuration. Podman shows its first 12 characters in `podman images`.
- `Digest` is the SHA-256 hash of the manifest, the small JSON document on the registry that lists the configuration and the layers.
- `RepoTags` lists every name and tag that points to this image in your store.
- `RepoDigests` lists the image as `name@digest`. A name with a digest always means exactly these bytes. The extra digest here is the image index, a list on the registry with one manifest per processor architecture.
- `Architecture` and `Os` say which processor and operating system the image is built for.
- `Size` is the size of the image in your store, in bytes.
- `RootFS.Layers`, further down, lists the hash of each layer, from the bottom layer to the top one.

## Pick one field with --format

Reading the whole JSON is slow when you need one value. The `--format` flag takes a Go template, a small text pattern in which `{{.Name}}` prints the field `Name`. A dot between names goes one level deeper. Ask the nginx image how it starts:

```sh
podman image inspect --format 'Entrypoint={{.Config.Entrypoint}} Cmd={{.Config.Cmd}} User={{.Config.User}} WorkingDir={{.Config.WorkingDir}}' docker.io/library/nginx:1.30.8-alpine
```

```text
Entrypoint=[/docker-entrypoint.sh] Cmd=[nginx -g daemon off;] User= WorkingDir=/
```

The entrypoint is the program the container starts. Podman passes the command (`Cmd`) to it as arguments, and arguments you type after the image name in `podman run` replace `Cmd`. `User` is empty, so the process runs as root inside the container. Now read the port, the stop signal and the labels:

```sh
podman image inspect --format '{{.Config.ExposedPorts}} {{.Config.StopSignal}}' docker.io/library/nginx:1.30.8-alpine
podman image inspect --format '{{json .Config.Labels}}' docker.io/library/nginx:1.30.8-alpine
```

```text
map[80/tcp:{}] SIGQUIT
{"maintainer":"NGINX Docker Maintainers <docker-maint@nginx.com>"}
```

An exposed port is a note from the image author that the program listens on port 80 over TCP. It does not publish anything; you still need `-p` on `podman run`. The stop signal is the signal `podman stop` sends first. A label is a key and value pair that the author attaches to the image, and `json` prints a field as JSON. Every image has a configuration, so these commands work on any image in your store.

## Read the build steps with podman history

The configuration says what the image does now. `podman history` shows how it got there: one line for each step of the build, newest step first.

```sh
podman history docker.io/library/nginx:1.30.8-alpine
```

These are the first 8 of 20 lines:

```text
ID            CREATED      CREATED BY                                     SIZE        COMMENT
1d470c503b92  2 weeks ago  RUN /bin/sh -c set -x     && apkArch="$(ca...  49.4MB      buildkit.dockerfile.v0
<missing>     2 weeks ago  ENV ACME_VERSION=0.4.2                         0B          buildkit.dockerfile.v0
<missing>     2 weeks ago  ENV NJS_RELEASE=1                              0B          buildkit.dockerfile.v0
<missing>     2 weeks ago  ENV NJS_VERSION=1.0.2                          0B          buildkit.dockerfile.v0
<missing>     2 weeks ago  CMD ["nginx" "-g" "daemon off;"]               0B          buildkit.dockerfile.v0
<missing>     2 weeks ago  STOPSIGNAL SIGQUIT                             0B          buildkit.dockerfile.v0
<missing>     2 weeks ago  EXPOSE map[80/tcp:{}]                          0B          buildkit.dockerfile.v0
<missing>     2 weeks ago  ENTRYPOINT ["/docker-entrypoint.sh"]           0B          buildkit.dockerfile.v0
```

`CREATED BY` is the instruction from the Containerfile, the text file of build instructions. `SIZE` is how much that step added. Steps such as `ENV`, `EXPOSE` and `STOPSIGNAL` only change the configuration, so they add `0B` and no layer. That is why the nginx image has 20 history lines but only 8 layers. Only the newest line has an ID, the image ID itself. The other steps were built on another machine, and the registry sends only the final image, not each step as an image of its own. Podman shows `<missing>` for them. Add `--no-trunc` to print the full `CREATED BY` text instead of cutting it.

![Diagram: the history lines of an image, with the steps that add a layer marked](images/history-and-layers.svg)

The drawing shows that only some build steps add a layer, while every step appears in the history.

You can now read what an image does and how it was built, as long as it is in your store. To read an image this way you had to pull it first. The open question is how to read an image that is still on a registry.

## Common pitfalls

> [!WARNING]
> - `EXPOSE` in the image does not publish a port. Without `-p` on `podman run`, nothing on the host reaches the container.
> - Field names in `--format` are case sensitive. `{{.config.cmd}}` fails; write `{{.Config.Cmd}}`.
> - `<missing>` in `podman history` is not an error. It means the step was built elsewhere and has no image of its own in your store.
> - `Digest` is not the image ID. The ID hashes the configuration; the digest hashes the manifest on the registry.
