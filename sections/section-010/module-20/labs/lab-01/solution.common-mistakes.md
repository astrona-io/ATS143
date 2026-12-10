---
title: Common mistakes
order: 30
summary: The mistakes the checks reject, with the symptom and the fix for each.
---
# Copy Files, Filter Logs And Exec As Another User — Common Mistakes

These are the mistakes that make a check fail, with what you see and how to fix it.

## The page landed on the host

Symptom: `status-page` fails with `Missing /usr/share/nginx/html/status.html inside beacon-143`.

`podman cp ~/beacon-143/status.html /usr/share/nginx/html/` has no container name in the destination, so Podman treats both paths as host paths. Put `beacon-143:` in front of the container path.

## The page went to the wrong folder

Symptom: `status-page` fails, and `curl` prints a `404 Not Found` page.

nginx serves only `/usr/share/nginx/html`. Copy the page into that folder with the name `status.html`.

## The configuration was edited or typed by hand

Symptom: `default-conf` fails with `differs from /etc/nginx/conf.d/default.conf`.

The copy must match the file in the container byte for byte. Copy it again with `podman cp beacon-143:/etc/nginx/conf.d/default.conf ~/beacon-143/default.conf`.

## The whole log was saved

Symptom: `error-lines` fails with `errors.log holds lines without ERROR`.

Pass the log through `grep ERROR` before you save it, and use `>` to replace the file instead of `>>`, which adds to it.

## The folder for the error file is missing

Symptom: your shell prints `No such file or directory`, and `error-lines` fails with `Missing file ~/probe-143/errors.log`.

Create the folder first with `mkdir -p ~/probe-143`.

## The file belongs to root

Symptom: `handover` fails with `/tmp/handover.txt must belong to nginx, not root`.

Without `-u`, `podman exec` runs as `root`. Remove the file with `podman exec beacon-143 rm /tmp/handover.txt` and create it again with `podman exec -u nginx beacon-143 touch /tmp/handover.txt`.
