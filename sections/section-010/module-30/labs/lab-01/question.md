# Set Environment Variables And Override An Entrypoint

You work as `student` on a Fedora 45 machine with Podman installed. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in your store. The env file `~/cargo-143/app.env` holds the settings for a cargo container.

1. Run a container named `cargo-143` in the background from `docker.io/library/busybox:1.37.0` with the command `sleep 3600`. It must get every variable from `~/cargo-143/app.env`, except that `CARGO_LIMIT` must be `80`. Do not change the file.
2. Run a container named `beacon-143` in the background from `docker.io/library/nginx:1.30.8-alpine`, with host port `8343` published to container port `80`. Keep the entrypoint and the command of the image, and set `NGINX_ENTRYPOINT_QUIET_LOGS=1` so its log has no lines from `/docker-entrypoint.sh`.
3. Run a container named `probe-143` from `docker.io/library/busybox:1.37.0` with the entrypoint `/bin/echo` and the two arguments `probe ready`. Keep the container after it exits.

Done when `cargo-143` and `beacon-143` are running with the settings above and `probe-143` has exited with code 0 after printing `probe ready`. Work as `student`, not as root, and do not build a new image.
