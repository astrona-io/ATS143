---
title: Common mistakes
order: 30
summary: The mistakes the checks reject, with the symptom and the fix for each.
---
# Move Images As Archives And Push A Multi-Arch Manifest List — Common Mistakes

These are the mistakes that make a check fail, with what you see and how to fix it.

## Saving without -m

Symptom: `archive-saved` fails with "holds another image as quay.io/podman/hello:latest".

Without `-m`, Podman writes only the first image into the archive and puts both names on it. Remove the file and save again with `podman save -m -o`.

## Saving into an existing file

Symptom: `podman save -m -o` stops with `docker-archive doesn't support modifying existing images`.

Podman does not add to an archive that already exists. Remove `~/backup-143/images.tar` and save again.

## Using the oci-archive format

Symptom: `podman save` stops with `unsupported format "oci-archive" for saving multiple images`, or `archive-saved` fails with "is missing or is not a docker-archive".

Keep the default `docker-archive` format for this task.

## Tagging instead of loading

Symptom: `image-loaded` fails with "is not the image from ~/incoming-143/tool-143.tar".

You gave `localhost/tool-143:2.0` to another image with `podman tag`. Remove that name with `podman rmi localhost/tool-143:2.0` and run `podman load -i ~/incoming-143/tool-143.tar`.

## Swapping the list and the image

Symptom: `podman manifest add` fails, or the list ends up with the wrong entries.

`podman manifest add` takes the list first and the image second. Remove a broken list with `podman manifest rm localhost:5000/multi-143:1.0` and build it again.

## Forgetting to push, or a list with extra entries

Symptom: `manifest-pushed` fails with "has no multi-143/manifests/1.0" or "must list exactly linux/amd64 and linux/arm64".

The list exists only in your store until `podman manifest push`. Add exactly the two `base/busybox-143` images, nothing else, and push again.

## Using sudo

Symptom: the checks do not see your images or your archive.

`sudo podman` works with root's store. Run every command as `student`.
