# Run, Inspect And Remove A Web Server

You work as `student` on a Fedora 45 machine with Podman installed. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in your store. A stopped container named `old-143` is left over from earlier work.

1. Run a container named `web-143` in the background from `docker.io/library/nginx:1.30.8-alpine`. Publish host port `8143` to container port `80`.
2. Inside `web-143`, create the file `/usr/share/nginx/html/health.txt` with the single word `ready`, so that `http://localhost:8143/health.txt` returns it.
3. Save the full ID of the image that `web-143` runs from in `~/web-143/image-id.txt`.
4. Remove the container `old-143`.

Done when `web-143` is running and serves `health.txt`, the image ID file matches, and `old-143` is gone. Work as `student`, not as root, and keep the image `docker.io/library/busybox:1.37.0`.
