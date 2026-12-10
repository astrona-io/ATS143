#!/usr/bin/env bash
# Lab: Fedora 45 with the pinned Podman, a systemd user session for student,
# nginx and busybox in the rootless store, and the lab registry on
# localhost:5000 holding localhost:5000/tools/probe-143:2.1, an image that is
# in no container store of the machine.
set -euo pipefail
lab="ats-143-lab-020-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/helpers.sh"
install_podman
enable_linger
preload_image "$IMAGE_NGINX" "$IMAGE_BUSYBOX"
start_lab_registry
copy_image root "$IMAGE_BUSYBOX"
as_student podman rmi -f --ignore localhost:5000/tools/probe-143:2.1 >/dev/null
as_student rm -rf /home/student/answers-143
# Build the probe image in the root store, push it to the lab registry and
# remove it again, so it exists only on the registry.
build_directory="$(mktemp -d)"
printf '%s\n' \
  'FROM docker.io/library/busybox:1.37.0' \
  'LABEL org.opencontainers.image.version="2.1" io.astrona.owner="cargo-crew"' \
  'CMD ["sleep", "3600"]' >"$build_directory/Containerfile"
sudo podman build --pull=never -q -t localhost:5000/tools/probe-143:2.1 "$build_directory" >/dev/null
sudo podman push -q --tls-verify=false localhost:5000/tools/probe-143:2.1
sudo podman rmi localhost:5000/tools/probe-143:2.1 >/dev/null
rm -rf "$build_directory"
