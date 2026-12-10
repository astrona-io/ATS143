#!/usr/bin/env bash
# Reference solution: save busybox and hello into one archive, load the
# incoming archive, then build and push a manifest list of the two busybox
# images in the lab registry.
set -euo pipefail
lab="ats-143-lab-020-04-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student mkdir -p /home/student/backup-143
as_student podman save -q -m -o /home/student/backup-143/images.tar docker.io/library/busybox:1.37.0 quay.io/podman/hello:latest
as_student podman load -q -i /home/student/incoming-143/tool-143.tar >/dev/null
as_student podman manifest create localhost:5000/multi-143:1.0 >/dev/null
as_student podman manifest add localhost:5000/multi-143:1.0 docker://localhost:5000/base/busybox-143:amd64 >/dev/null
as_student podman manifest add localhost:5000/multi-143:1.0 docker://localhost:5000/base/busybox-143:arm64 >/dev/null
as_student podman manifest push -q localhost:5000/multi-143:1.0
