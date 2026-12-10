#!/usr/bin/env bash
# Lab: Fedora 45 with the pinned Podman and podman-compose, a systemd user
# session for student, nginx and valkey in the rootless store, the Compose file
# ~/shop-143/compose.yaml, and podman.socket turned off for student.
set -euo pipefail
lab="ats-143-lab-030-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/helpers.sh"
install_podman
enable_linger
preload_image "$IMAGE_NGINX" "$IMAGE_VALKEY"
write_student_file shop-143/compose.yaml <<'YAML'
services:
  web:
    image: docker.io/library/nginx:1.30.8-alpine
    ports:
      - "8143:80"
  cache:
    image: docker.io/valkey/valkey:9.2.1-alpine
YAML
as_student systemctl --user disable --now podman.socket >/dev/null 2>&1 || true
