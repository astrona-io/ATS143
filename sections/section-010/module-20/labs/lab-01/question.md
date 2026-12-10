# Copy Files, Filter Logs And Exec As Another User

You work as `student` on a Fedora 45 machine with Podman installed. The nginx container `beacon-143` runs with host port `8243` published to container port `80`. The busybox container `probe-143` has written its status lines to its log and now waits. The page `~/beacon-143/status.html` is on the host.

1. Copy `~/beacon-143/status.html` into `beacon-143`, so that `http://localhost:8243/status.html` serves it.
2. Copy `/etc/nginx/conf.d/default.conf` from `beacon-143` to `~/beacon-143/default.conf`.
3. Save only the log lines of `probe-143` that contain `ERROR` to `~/probe-143/errors.log`.
4. Inside `beacon-143`, create the file `/tmp/handover.txt`, owned by the user `nginx`.

Done when nginx serves the page, the configuration copy matches the file in the container, the error file holds every `ERROR` line and nothing else, and `handover.txt` belongs to `nginx`. Work as `student`, not as root, and keep both containers running.
