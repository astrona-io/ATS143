---
title: Common mistakes
order: 30
summary: The mistakes the checks reject, with the symptom and the fix for each.
---
# Free Disk Space Without Losing Work — Common Mistakes

These are the mistakes that make a check fail, with what you see and how to fix it.

## Pruning with -a

Symptom: every check fails with "The image localhost/keep-143:1.0 was removed; keep it".

`podman image prune -a` and `podman system prune -a` remove every image no container uses, including the images you were asked to keep. The removed images cannot come back in this lab. Start a new attempt and prune without `-a`.

## Resetting the store

Symptom: every check fails with "The running container svc-143 was removed".

`podman system reset` removes everything, including running containers. Start a new attempt and use the prune commands.

## Leaving the valkey image

Symptom: `stopped-removed` and `dangling-removed` pass, `unused-removed` fails.

The valkey image has a name, so prunes without `-a` keep it. Remove it by name: `podman rmi docker.io/valkey/valkey:9.2.1-alpine`.

## Working as root

Symptom: the checks still list the leftovers after `sudo podman container prune`.

`sudo` works on root's store, which is separate. Run the commands as `student`, without `sudo`.
