#!/usr/bin/env bash
# Reference solution: run beacon-143 with the policy always, enable
# podman-restart.service, run cargo-143 with limits and lower the memory
# limit of probe-143.
set -euo pipefail
lab="ats-143-lab-010-04-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student podman run -d --name beacon-143 --restart always -p 8343:80 docker.io/library/nginx:1.30.8-alpine >/dev/null
as_student systemctl --user enable podman-restart.service
as_student podman run -d --name cargo-143 --memory 256m --cpus 0.5 docker.io/valkey/valkey:9.2.1-alpine >/dev/null
as_student podman update --memory 128m probe-143 >/dev/null
