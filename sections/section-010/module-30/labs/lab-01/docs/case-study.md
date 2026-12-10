---
learning_objectives:
- Set environment variables from an env file and with -e, and know which value wins
- Run a container with the entrypoint and the command of its image
- Replace the entrypoint of an image with --entrypoint
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The images `docker.io/library/nginx:1.30.8-alpine` and `docker.io/library/busybox:1.37.0` are in the container store of `student`. The file `~/cargo-143/app.env` sets `CARGO_MODE`, `CARGO_LIMIT` and `GREETING`. No container named `cargo-143`, `beacon-143` or `probe-143` exists yet.
