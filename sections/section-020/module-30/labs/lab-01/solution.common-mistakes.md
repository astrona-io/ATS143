---
title: Common mistakes
order: 30
summary: The mistakes the checks reject, with the symptom and the fix for each.
---
# Trust A Private Registry And Push With TLS Verification — Common Mistakes

These are the mistakes that make a check fail, with what you see and how to fix it.

## A folder name without the port

Symptom: the login still fails with `x509: certificate signed by unknown authority`, and `ca-trusted` fails.

Fix: the folder must be named `localhost:5443`, the registry part of the image name with its port. A folder named `localhost` or `127.0.0.1:5443` is not read for this registry.

## The wrong file ending

Symptom: the file is in `~/.config/containers/certs.d/localhost:5443`, but the login still fails with the certificate error.

Fix: Podman reads a certificate authority only from a file ending in `.crt`. Name the file `ca.crt`.

## Switching the check off

Symptom: the push works, but `ca-trusted` and `pushed` fail and name a `registries.conf` file.

Fix: remove the entry for `localhost:5443` from that file, put the certificate authority in `certs.d` and push again. `insecure = true` and `--tls-verify=false` skip the check that the registry is the real one.

## Logging in with sudo or another auth file

Symptom: `podman login` printed `Login Succeeded!`, but `logged-in` fails.

Fix: log in as `student` without `sudo` and without `--authfile`. `sudo podman login` stores the login for root, and `--authfile` writes another file than the default one the check reads.

## Pushing another image

Symptom: `pushed` fails with `localhost:5443/tools/busybox-143:1.37.0 is not docker.io/library/busybox:1.37.0`.

Fix: tag exactly `docker.io/library/busybox:1.37.0` as `localhost:5443/tools/busybox-143:1.37.0` and push again.
