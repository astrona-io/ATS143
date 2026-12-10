#!/usr/bin/env bash
# Lab: Fedora 45 with the pinned Podman, a systemd user session for student,
# nginx and busybox in the rootless store, and the env file ~/cargo-143/app.env.
set -euo pipefail
lab="ats-143-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/helpers.sh"
install_podman
enable_linger
preload_image "$IMAGE_NGINX" "$IMAGE_BUSYBOX"
as_student podman rm -f --ignore cargo-143 beacon-143 probe-143 >/dev/null
printf '%s\n' '# settings for the cargo-143 container' 'CARGO_MODE=bulk' 'CARGO_LIMIT=40' 'GREETING=hello world' \
  | write_student_file cargo-143/app.env
