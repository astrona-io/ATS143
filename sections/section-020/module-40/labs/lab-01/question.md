# Move Images As Archives And Push A Multi-Arch Manifest List

You work as `student` on a Fedora 45 machine with Podman installed. Your store holds `docker.io/library/busybox:1.37.0` and `quay.io/podman/hello:latest`. The archive `~/incoming-143/tool-143.tar` came from another machine. A registry runs on `localhost:5000` over plain HTTP, and it holds `localhost:5000/base/busybox-143:amd64` and `localhost:5000/base/busybox-143:arm64`, one busybox image for each platform.

1. Save `docker.io/library/busybox:1.37.0` and `quay.io/podman/hello:latest` together into the single archive file `~/backup-143/images.tar`.
2. Load `~/incoming-143/tool-143.tar` so that `localhost/tool-143:2.0` is in your store.
3. Publish `localhost:5000/multi-143:1.0` as a manifest list with exactly two entries, `linux/amd64` and `linux/arm64`, that point to the two `base/busybox-143` images, and make sure the registry holds both images under `multi-143`.

Done when the archive holds both images with their names, the loaded image is in your store and the registry serves the manifest list. Work as `student`, not as root, and do not change the `base/busybox-143` tags.
