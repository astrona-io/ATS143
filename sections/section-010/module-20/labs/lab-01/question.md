# Push Images From Two Registries To The Lab Registry

You work as `student` on a Fedora 45 machine with Podman installed. Your store holds `quay.io/podman/hello:latest` and `docker.io/library/busybox:1.37.0`. A registry runs on `localhost:5000`, and Podman already reaches it over plain HTTP.

1. Push `quay.io/podman/hello:latest` to the lab registry as `localhost:5000/apps/hello-143:1.0`.
2. Push `docker.io/library/busybox:1.37.0` to the lab registry as `localhost:5000/tools/busybox-143:1.37.0`.
3. Afterwards, remove the two `localhost:5000` names from your store, but keep `quay.io/podman/hello:latest` and `docker.io/library/busybox:1.37.0`.

Done when the registry serves both images under the new names and your store lists only the two original names. Work as `student`, not as root.
