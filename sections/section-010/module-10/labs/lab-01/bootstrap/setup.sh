#!/usr/bin/env bash
# Lab: Fedora 45 with the pinned Podman, a systemd user session for student,
# nginx and busybox in the rootless store, and a stopped container old-143.
set -euo pipefail
lab="ats-143-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/helpers.sh"
install_podman
enable_linger
preload_image "$IMAGE_NGINX" "$IMAGE_BUSYBOX"
as_student podman rm -f --ignore old-143 web-143 >/dev/null
as_student podman run --name old-143 "${IMAGE_BUSYBOX%@*}" true
