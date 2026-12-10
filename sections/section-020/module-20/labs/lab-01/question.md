# Read Image Settings Locally And On A Registry

You work as `student` on a Fedora 45 machine with Podman and skopeo installed. The image `docker.io/library/nginx:1.30.8-alpine` is in your store. The registry on `localhost:5000` speaks plain HTTP and holds the image `localhost:5000/tools/probe-143:2.1`, which is not in your store. The directory `~/answers-143` does not exist yet.

1. Save the port that `docker.io/library/nginx:1.30.8-alpine` exposes, in the form `80/tcp`, in `~/answers-143/nginx-port.txt`.
2. Save the stop signal of `docker.io/library/nginx:1.30.8-alpine` in `~/answers-143/stop-signal.txt`.
3. Save the value of the label `io.astrona.owner` of `localhost:5000/tools/probe-143:2.1` in `~/answers-143/probe-owner.txt`.
4. Save the digest of `localhost:5000/tools/probe-143:2.1` on the registry, starting with `sha256:`, in `~/answers-143/probe-digest.txt`.

Done when each file holds only its value on one line. Work as `student`, not as root, and do not pull `localhost:5000/tools/probe-143:2.1` into any container store.
