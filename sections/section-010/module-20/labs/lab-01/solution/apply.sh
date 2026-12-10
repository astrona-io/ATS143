#!/usr/bin/env bash
# Reference solution: copy the page into beacon-143, copy its default.conf out,
# save the ERROR lines of probe-143 and create /tmp/handover.txt as nginx.
set -euo pipefail
lab="ats-143-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student podman cp /home/student/beacon-143/status.html beacon-143:/usr/share/nginx/html/status.html
as_student podman cp beacon-143:/etc/nginx/conf.d/default.conf /home/student/beacon-143/default.conf
as_student mkdir -p /home/student/probe-143
as_student sh -c 'podman logs probe-143 2>&1 | grep ERROR > /home/student/probe-143/errors.log'
as_student podman exec -u nginx beacon-143 touch /tmp/handover.txt
