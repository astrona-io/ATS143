# Inspect Without Pulling

`podman image inspect` only reads images that are already in your store. Pulling an image just to read its labels or its default command costs time and disk space, and the image may be large. Often you only want to answer a short question first: which tags exist, which digest a tag points to now, or which version label the image carries. A registry can answer these questions without sending you the layers.

## Ask the registry with skopeo

Skopeo is a command-line tool from the same project as Podman. It copies and reads images on registries without a container store of its own, and it is installed in your playground next to Podman. `skopeo inspect` downloads only the manifest and the image configuration, which are a few kilobytes, and prints a summary. The image name starts with `docker://`, which tells skopeo that the image is on a registry.

Your playground registry on `localhost:5000` holds the image `localhost:5000/tools/probe:2.1`. That registry speaks plain HTTP, not HTTPS, so add `--tls-verify=false`. TLS (Transport Layer Security) is the encryption that HTTPS uses; this flag tells skopeo to use plain HTTP and to skip the certificate check.

```sh
skopeo inspect --tls-verify=false docker://localhost:5000/tools/probe:2.1
```

This output is from a Mac whose Podman machine is `arm64`. Your digest, dates, `Architecture` and the `io.buildah.version` label differ:

```text
{
    "Name": "localhost:5000/tools/probe",
    "Digest": "sha256:151147f58892f370963210f94e23aa0bf353f163d20b92b93ccfeec133d8d384",
    "RepoTags": [
        "2.1"
    ],
    "Created": "2026-12-10T07:25:42.708991838Z",
    "DockerVersion": "",
    "Labels": {
        "io.astrona.owner": "probe-team",
        "io.buildah.version": "1.45.0",
        "org.opencontainers.image.version": "2.1"
    },
    "Architecture": "arm64",
    "Os": "linux",
    "Layers": [
        "sha256:daebc53c320553f95b8551ed22c170b7673265df60d8b2d71c82065a923cd66b"
    ],
```

The output ends with `LayersData` and `Env`, left out here. `Digest` is the manifest digest, the same value Podman would show after a pull. `RepoTags` lists every tag of the repository on the registry, not only the one you asked for. `Labels` and `Env` come from the image configuration. `Layers` lists the compressed layers as the registry stores them, so these hashes differ from `RootFS.Layers` in `podman image inspect`, which lists the uncompressed layers.

Now check your own store:

```sh
podman images localhost:5000/tools/probe
```

```text
REPOSITORY  TAG         IMAGE ID    CREATED     SIZE
```

The list is empty. Skopeo talked to the registry and kept nothing; no layer and no image entry reached your store.

![Diagram: podman pull copies layers into the store, skopeo inspect reads only the manifest and configuration](images/inspect-without-pulling.svg)

The drawing shows that `podman pull` fills your store, while `skopeo inspect` reads two small documents and stores nothing.

## Pick fields and list tags

Skopeo takes a Go template with `--format`, just like Podman. The digest and one label are the values you need most often. A label name with dots needs `index`, because a dot in `{{.Labels.io.astrona.owner}}` would mean a deeper field:

```sh
skopeo inspect --tls-verify=false --format '{{.Digest}}' docker://localhost:5000/tools/probe:2.1
skopeo inspect --tls-verify=false --format '{{index .Labels "io.astrona.owner"}}' docker://localhost:5000/tools/probe:2.1
```

```text
sha256:151147f58892f370963210f94e23aa0bf353f163d20b92b93ccfeec133d8d384
probe-team
```

To list only the tags of a repository, use `skopeo list-tags`. Its name has no tag, because you ask about the repository:

```sh
skopeo list-tags --tls-verify=false docker://localhost:5000/tools/probe
```

```text
{
    "Repository": "localhost:5000/tools/probe",
    "Tags": [
        "2.1"
    ]
}
```

On a public registry, a repository can have hundreds of tags, and `skopeo inspect` prints them all in `RepoTags`. Add `--no-tags` (short `-n`) to leave that list empty when you only need the other fields.

## Read the manifest and the configuration

The summary leaves some facts out, for example `Cmd` and `ExposedPorts`. Two flags print the documents themselves. `--config` prints the full image configuration, and you can still pick a field with `--format`:

```sh
skopeo inspect --tls-verify=false --config --format '{{.Config.Cmd}}' docker://localhost:5000/tools/probe:2.1
```

```text
[sleep 3600]
```

`--raw` prints the manifest exactly as the registry sends it, on one line. For the probe image it is an OCI image manifest. OCI (Open Container Initiative) is the group that defines the standard image format. The `config` digest in it is the image ID, and `layers` lists the layer blobs. For a multi-architecture image such as `docker.io/library/busybox:1.37.0`, `--raw` prints the image index instead: a list of manifests, each with a `platform` that names the architecture. Plain `skopeo inspect` follows that index to the manifest for the architecture of your machine, but `Digest` stays the digest of the index.

If you leave out `--tls-verify=false` on a plain HTTP registry, skopeo fails with `http: server gave HTTP response to HTTPS client`. A file in `/etc/containers/registries.conf.d/` can mark a registry as `insecure = true` for every tool of the project, and the playground has one. The explicit flag works either way, so the commands here keep it.

You can now read an image from your store with Podman and an image on a registry with skopeo. The values match: the digest, the labels and the configuration are the same whichever tool you ask.

## Common pitfalls

> [!WARNING]
> - Forgetting `docker://` before the name. Skopeo stops with `unknown transport`; it needs a transport, the prefix that says where the image lives.
> - Using `--tls-verify=false` on a public registry. Keep it for your own plain HTTP registries only; it removes the check that you talk to the real server.
> - Writing `{{.Labels.io.astrona.owner}}`. It prints `<no value>`; label names with dots need `{{index .Labels "io.astrona.owner"}}`.
> - Comparing `Layers` from skopeo with `RootFS.Layers` from Podman. The first are compressed blobs, the second uncompressed layers, so the hashes never match.
