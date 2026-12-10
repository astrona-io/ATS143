#!/usr/bin/env bash
# Reference solution: start the Compose project, turn on the user API socket
# and add the docker alias to ~/.bashrc.
set -euo pipefail
lab="ats-143-lab-030-01-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student bash -c 'cd /home/student/shop-143 && podman compose up -d' >/dev/null 2>&1
as_student systemctl --user enable --now podman.socket >/dev/null 2>&1
echo 'alias docker=podman' | as_student tee -a /home/student/.bashrc >/dev/null
