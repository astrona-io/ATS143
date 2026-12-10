#!/usr/bin/env bash
# Lab: Fedora 45 with the pinned Podman, a systemd user session for student,
# nginx and busybox in the rootless store, the running containers beacon-143
# (nginx on host port 8243) and probe-143 (busybox that wrote five log lines),
# and the page ~/beacon-143/status.html on the host.
set -euo pipefail
lab="ats-143-lab-010-02-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/helpers.sh"
install_podman
enable_linger
preload_image "$IMAGE_NGINX" "$IMAGE_BUSYBOX"
as_student podman rm -f --ignore -t 0 beacon-143 probe-143 >/dev/null
as_student rm -rf /home/student/beacon-143 /home/student/probe-143
as_student podman run -d --name beacon-143 -p 8243:80 "${IMAGE_NGINX%@*}" >/dev/null
as_student podman run -d --name probe-143 "${IMAGE_BUSYBOX%@*}" sh -c \
  'echo "INFO probe-143 started"; echo "ERROR sensor 7 offline"; echo "INFO retry 1"; echo "ERROR sensor 9 offline"; echo "INFO waiting"; exec sleep 86400' >/dev/null
printf '<h1>beacon-143 online</h1>\n' | write_student_file beacon-143/status.html
wait_as_student 30 curl -fsS --max-time 2 http://127.0.0.1:8243/
