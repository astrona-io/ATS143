# Free Disk Space Without Losing Work

You work as `student` on a Fedora 45 machine with Podman installed. The store holds leftovers from earlier work: stopped containers, images left without a name by rebuilds of `localhost/app-143:latest`, and the image `docker.io/valkey/valkey:9.2.1-alpine`, which nothing uses any more. The container `svc-143` serves traffic, and the image `localhost/keep-143:1.0` is kept on purpose.

1. Remove every stopped container.
2. Remove every dangling image.
3. Remove the image `docker.io/valkey/valkey:9.2.1-alpine`.

Done when no stopped container and no dangling image is left, and the valkey image is gone. Work as `student`, not as root. Keep `svc-143` running, and keep `localhost/keep-143:1.0`, `localhost/app-143:latest` and the image of `svc-143`.
