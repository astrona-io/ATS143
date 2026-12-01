#!/usr/bin/env bash
# Lab: Fedora 45 with the pinned Podman, a systemd user session for student,
# a running container svc-143, two exited containers, two dangling images
# from rebuilds of localhost/app-143, the unused valkey image and the tag
# localhost/keep-143:1.0 that must survive.
set -euo pipefail
lab="ats-143-lab-010-04-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/helpers.sh"
install_podman
enable_linger
preload_image "$IMAGE_NGINX" "$IMAGE_BUSYBOX" "$IMAGE_VALKEY"
as_student podman rm -f --ignore svc-143 scratch-143-1 scratch-143-2 >/dev/null
as_student podman run -d --name svc-143 "${IMAGE_NGINX%@*}" >/dev/null
as_student podman run --name scratch-143-1 "${IMAGE_BUSYBOX%@*}" true
as_student podman run --name scratch-143-2 "${IMAGE_BUSYBOX%@*}" sh -c 'echo done'
as_student podman tag "${IMAGE_BUSYBOX%@*}" localhost/keep-143:1.0
# Each build moves the name localhost/app-143:latest to a new image, so the
# two earlier builds stay behind as dangling images.
for version in 1 2 3; do
  printf 'FROM %s\nRUN echo %s > /version-143\n' "${IMAGE_BUSYBOX%@*}" "$version" |
    write_student_file build-143/Containerfile
  as_student podman build -q -t localhost/app-143:latest /home/student/build-143 >/dev/null
done
