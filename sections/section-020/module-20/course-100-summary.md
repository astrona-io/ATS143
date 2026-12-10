# Summary

An image is a set of layers plus a configuration. The layers hold the files of the container. The configuration holds the entrypoint, the default command, the environment variables, the user, the working directory, the exposed ports, the stop signal and the labels. When a container behaves in a way you did not expect, the configuration of its image is the first place to look.

`podman image inspect` prints that configuration together with the facts Podman keeps about an image in your store: the image ID, the digest, every name and tag, the architecture, the size and the list of layers. The `--format` flag takes a Go template, so `{{.Config.Cmd}}` or `{{json .Config.Labels}}` prints one value. An exposed port is only a note from the image author; it publishes nothing.

`podman history` lists the build steps of an image, newest first. Steps such as `RUN`, `COPY` and `ADD` add a layer, while `ENV`, `CMD`, `EXPOSE` and `STOPSIGNAL` only change the configuration and show `0B`. Steps built on another machine show `<missing>` as their ID, because the registry sends only the final image.

Skopeo reads an image on a registry without pulling it. `skopeo inspect` downloads only the manifest and the configuration, prints the digest, the tags, the labels and the layers, and leaves your store unchanged. `--config` prints the full configuration, `--raw` prints the manifest or the image index as the registry sends it, and `skopeo list-tags` lists the tags of a repository.

Key facts:

- The image ID is the hash of the configuration; the digest is the hash of the manifest.
- Field names in `--format` are case sensitive, and label names with dots need `index`.
- `skopeo` needs the `docker://` prefix for an image on a registry.
- `--tls-verify=false` lets skopeo talk to a plain HTTP registry; keep it for your own test registries.

<!-- astrona:playground:destroy -->
