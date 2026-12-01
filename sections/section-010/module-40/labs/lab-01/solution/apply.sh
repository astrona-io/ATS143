#!/usr/bin/env bash
# Reference solution: prune stopped containers and dangling images, then
# remove the unused valkey image by name.
set -euo pipefail
lab="ats-143-lab-010-04-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student podman container prune -f >/dev/null
as_student podman image prune -f >/dev/null
as_student podman rmi docker.io/valkey/valkey:9.2.1-alpine >/dev/null
