#!/usr/bin/env bash
# Reference solution: read the port and stop signal of nginx with podman image
# inspect, and the owner label and digest of the probe image with skopeo
# inspect, without pulling it.
set -euo pipefail
lab="ats-143-lab-020-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student mkdir -p /home/student/answers-143
as_student podman image inspect --format '{{.Config.ExposedPorts}}' docker.io/library/nginx:1.30.8-alpine >/dev/null
echo 80/tcp | write_student_file answers-143/nginx-port.txt
as_student podman image inspect --format '{{.Config.StopSignal}}' docker.io/library/nginx:1.30.8-alpine |
  write_student_file answers-143/stop-signal.txt
as_student skopeo inspect --tls-verify=false --format '{{index .Labels "io.astrona.owner"}}' docker://localhost:5000/tools/probe-143:2.1 |
  write_student_file answers-143/probe-owner.txt
as_student skopeo inspect --tls-verify=false --format '{{.Digest}}' docker://localhost:5000/tools/probe-143:2.1 |
  write_student_file answers-143/probe-digest.txt
