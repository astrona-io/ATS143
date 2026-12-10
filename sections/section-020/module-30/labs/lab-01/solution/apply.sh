#!/usr/bin/env bash
# Reference solution: trust the lab certificate authority for student, log in
# as pilot with the password from a file, and push busybox with TLS
# verification on.
set -euo pipefail
lab="ats-143-lab-020-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/../bootstrap/helpers.sh"
as_student mkdir -p /home/student/.config/containers/certs.d/localhost:5443
as_student cp /home/student/registry-143/ca.crt /home/student/.config/containers/certs.d/localhost:5443/ca.crt
sudo cat /home/student/registry-143/password.txt | as_student podman login -u pilot --password-stdin localhost:5443 >/dev/null
as_student podman tag docker.io/library/busybox:1.37.0 localhost:5443/tools/busybox-143:1.37.0
as_student podman push -q localhost:5443/tools/busybox-143:1.37.0
