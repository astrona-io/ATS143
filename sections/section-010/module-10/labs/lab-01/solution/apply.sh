#!/usr/bin/env bash
# Reference solution: run web-143, write a page inside it, save its image ID
# and remove old-143.
set -euo pipefail
lab="ats-143-lab-010-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student podman run -d --name web-143 -p 8143:80 docker.io/library/nginx:1.30.8-alpine >/dev/null
as_student podman exec web-143 sh -c 'echo ready > /usr/share/nginx/html/health.txt'
as_student mkdir -p /home/student/web-143
as_student podman inspect --format '{{.Image}}' web-143 | write_student_file web-143/image-id.txt
as_student podman rm old-143 >/dev/null
