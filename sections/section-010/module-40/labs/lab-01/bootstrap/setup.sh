#!/usr/bin/env bash
# Lab: Fedora 45 with the pinned Podman, a systemd user session for student,
# nginx, busybox and valkey in the rootless store, podman-restart.service
# disabled for student, and a running container probe-143 without limits.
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
as_student podman rm -f --ignore beacon-143 cargo-143 probe-143 >/dev/null
as_student systemctl --user disable podman-restart.service >/dev/null 2>&1 || true
as_student podman run -d --name probe-143 "${IMAGE_BUSYBOX%@*}" sleep 86400 >/dev/null
# The grader checks that the learner updated this container and did not
# create a new probe-143.
# The bootstrap runs as the VM administrator user, so root writes the file.
sudo mkdir -p /var/lib/astrona-lab
as_student podman inspect --format '{{.Id}}' probe-143 | sudo tee /var/lib/astrona-lab/probe-143.id >/dev/null
sudo chmod 0644 /var/lib/astrona-lab/probe-143.id
