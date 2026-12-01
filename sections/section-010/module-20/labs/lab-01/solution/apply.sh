#!/usr/bin/env bash
# Reference solution: tag both images for localhost:5000, push them and
# remove the two localhost:5000 names again.
set -euo pipefail
lab="ats-143-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student podman tag quay.io/podman/hello:latest localhost:5000/apps/hello-143:1.0
as_student podman tag docker.io/library/busybox:1.37.0 localhost:5000/tools/busybox-143:1.37.0
as_student podman push -q localhost:5000/apps/hello-143:1.0
as_student podman push -q localhost:5000/tools/busybox-143:1.37.0
as_student podman rmi localhost:5000/apps/hello-143:1.0 localhost:5000/tools/busybox-143:1.37.0 >/dev/null
