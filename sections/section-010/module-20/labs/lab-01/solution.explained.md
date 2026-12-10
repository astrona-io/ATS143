---
title: Why it works
order: 20
summary: How podman cp, podman logs with grep and podman exec -u each produce the result the checks look for.
---
# Copy Files, Filter Logs And Exec As Another User — Why It Works

This page explains what each command changes and what the checks read back.

## Copying into the container

`podman cp` writes the file straight into the file system of `beacon-143`. A path with `beacon-143:` in front is inside the container, a path without it is on the host. Podman makes the copied file belong to the main user of the container, so nginx can read it and serves it at once, without a restart.

The check reads the page inside the container, fetches `http://localhost:8243/status.html` and compares both with `~/beacon-143/status.html` on the host.

## Copying out of the container

The same command with source and destination swapped reads the file from the container and writes a normal file of `student` on the host. The nginx image edits `default.conf` when the container starts, so the check compares your copy with the file in the running container, not with the file in the image.

## Filtering the log

conmon, the monitor program next to each container, passed every line that `probe-143` wrote to the log driver, which stores them. `podman logs` reads them back, and `grep ERROR` keeps only the lines with that word. `2>&1` makes sure lines from standard error reach `grep` too. The check reads the log again and compares its `ERROR` lines with your file, line by line.

## Running as another user

`podman exec` runs its command as the user the image names, `root` for nginx. `-u nginx` runs `touch` as `nginx` instead, so the new file belongs to `nginx`. The check runs `stat` inside the container and reads the owner name.
