# Keep Containers Running And Limit Their Resources

You work as `student` on a Fedora 45 machine with Podman installed. The images `docker.io/library/nginx:1.30.8-alpine`, `docker.io/library/busybox:1.37.0` and `docker.io/valkey/valkey:9.2.1-alpine` are in your store. The container `probe-143` runs from busybox without any limits.

1. Run a container named `beacon-143` in the background from `docker.io/library/nginx:1.30.8-alpine`. Publish host port `8343` to container port `80`, and give it the restart policy `always`.
2. Make sure your containers with a restart policy start again after the machine boots: enable `podman-restart.service` in the systemd user session of `student`.
3. Run a container named `cargo-143` in the background from `docker.io/valkey/valkey:9.2.1-alpine`, limited to 256 MiB of memory and half of one processor.
4. Lower the memory limit of the running container `probe-143` to 128 MiB.

Done when `beacon-143` and `cargo-143` run with these settings, `podman-restart.service` is enabled for `student`, and `probe-143` has the new limit. Work as `student`, not as root, keep lingering on for `student`, and do not remove or create `probe-143` again.
