#!/usr/bin/env bash
# Playground: Fedora 45 with the pinned Podman, a systemd user session for
# student, hello and busybox in the rootless store and the lab registry on
# localhost:5000 holding the amd64 and arm64 busybox images as
# base/busybox:amd64 and base/busybox:arm64.
set -euo pipefail
lab="ats-143-playground-020-04"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/helpers.sh"
install_podman
enable_linger
preload_image "$IMAGE_HELLO" "$IMAGE_BUSYBOX"
start_lab_registry

# The per-platform busybox 1.37.0 images inside the index of IMAGE_BUSYBOX.
BUSYBOX_AMD64=sha256:66a6306db78bf2dbf3487f293aa8d6990d8e506fdffab9cc43fe422becf886e4
BUSYBOX_ARM64=sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c

# Copy one per-platform image, unchanged, into the lab registry.
# copy_to_lab_registry <sha256:digest> <tag>
copy_to_lab_registry() {
  local digest="$1" tag="$2" attempt source
  for attempt in 1 2 3 4; do
    for source in mirror.gcr.io/library/busybox docker.io/library/busybox; do
      if sudo skopeo copy -q --dest-tls-verify=false "docker://$source@$digest" \
        "docker://localhost:5000/base/busybox:$tag"; then
        return 0
      fi
    done
    sleep $((attempt * 10))
  done
  printf 'Could not copy busybox %s into the lab registry\n' "$tag" >&2
  return 1
}
copy_to_lab_registry "$BUSYBOX_AMD64" amd64
copy_to_lab_registry "$BUSYBOX_ARM64" arm64
