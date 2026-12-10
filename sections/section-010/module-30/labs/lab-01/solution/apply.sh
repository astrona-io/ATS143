#!/usr/bin/env bash
# Reference solution: run cargo-143 with the env file and one -e override,
# run beacon-143 with quiet entrypoint logs, and run probe-143 with a new
# entrypoint.
set -euo pipefail
lab="ats-143-lab-010-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student podman run -d --name cargo-143 --env-file /home/student/cargo-143/app.env -e CARGO_LIMIT=80 \
  docker.io/library/busybox:1.37.0 sleep 3600 >/dev/null
as_student podman run -d --name beacon-143 -p 8343:80 -e NGINX_ENTRYPOINT_QUIET_LOGS=1 \
  docker.io/library/nginx:1.30.8-alpine >/dev/null
as_student podman run -d --name probe-143 --entrypoint /bin/echo \
  docker.io/library/busybox:1.37.0 probe ready >/dev/null
