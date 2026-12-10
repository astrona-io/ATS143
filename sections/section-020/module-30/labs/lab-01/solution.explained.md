---
title: Why it works
order: 20
summary: How certs.d, the auth file and the registry name work together, and what each check reads back.
---
# Trust A Private Registry And Push With TLS Verification — Why It Works

This page explains what each command changes and what the checks read back.

## The certificate authority file

Podman verifies the registry certificate on every HTTPS connection. The registry certificate is signed by the lab certificate authority, which is not in the system trust store. For each registry, Podman also reads the folder `certs.d/<registry>` in `~/.config/containers` for the current user and in `/etc/containers` for the machine. Every file in it that ends in `.crt` counts as a trusted certificate authority for that registry only.

The check `ca-trusted` compares `~/.config/containers/certs.d/localhost:5443/ca.crt` with the certificate authority of the registry. It also reads `registries.conf` and the files in `registries.conf.d`, for root and for `student`, and fails if one of them names `localhost:5443`. An `insecure = true` entry would skip the certificate check instead of fixing it.

## The login

`podman login` sends the user name and password to the registry. When the registry accepts them, Podman writes them to the default auth file, `$XDG_RUNTIME_DIR/containers/auth.json`. `--password-stdin` reads the password from standard input, so it never appears in the command line. The check `logged-in` runs `podman login --get-login localhost:5443` as `student`, which reads the same default file and must print `pilot`.

## The push

`podman tag` adds the name `localhost:5443/tools/busybox-143:1.37.0` to the busybox image; both names share one image ID. `podman push` sends the image to the registry in its name, with the login from the auth file. The check `pushed` asks the registry for the tag list of `tools/busybox-143` and for the manifest of `1.37.0`. The configuration digest in the manifest must equal the ID of `docker.io/library/busybox:1.37.0` in your store, so the registry holds that exact image. The check also needs the certificate authority file and no `insecure` entry, so a push made with TLS verification switched off does not count.
