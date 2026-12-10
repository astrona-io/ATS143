---
learning_objectives:
- Trust a private certificate authority and log in to a registry that needs a password
---
# Playground Guide: Private Registries

You work in a shell on a Fedora 45 virtual machine, logged in as `student`. Podman is installed, and the image `docker.io/library/busybox:1.37.0` is in your store. A private registry runs on `localhost:5443`. It uses HTTPS with a certificate from a private certificate authority, and it accepts only the user `pilot`. The certificate authority file is `~/registry/ca.crt`, and the password of `pilot` is in `~/registry/password.txt`. Keep this shell open while you work through the pages of the module.

## See the certificate error

```sh
podman login -u pilot --password-stdin localhost:5443 < ~/registry/password.txt
```

The login fails with `x509: certificate signed by unknown authority`, because nothing trusts the certificate authority yet.

## Trust the certificate authority

```sh
mkdir -p ~/.config/containers/certs.d/localhost:5443
cp ~/registry/ca.crt ~/.config/containers/certs.d/localhost:5443/ca.crt
ls ~/.config/containers/certs.d/localhost:5443/
```

## Log in and read the auth file

```sh
podman login -u pilot --password-stdin localhost:5443 < ~/registry/password.txt
podman login --get-login localhost:5443
ls -l "$XDG_RUNTIME_DIR/containers/auth.json"
cat "$XDG_RUNTIME_DIR/containers/auth.json"
```

## Push and pull with the login

```sh
podman tag docker.io/library/busybox:1.37.0 localhost:5443/tools/busybox:1.37.0
podman push localhost:5443/tools/busybox:1.37.0
podman rmi localhost:5443/tools/busybox:1.37.0
podman pull localhost:5443/tools/busybox:1.37.0
```

## Log out and use another auth file

```sh
podman logout localhost:5443
podman pull localhost:5443/tools/busybox:1.37.0
podman login --authfile ~/registry/auth.json -u pilot --password-stdin localhost:5443 < ~/registry/password.txt
podman login --get-login localhost:5443
REGISTRY_AUTH_FILE=~/registry/auth.json podman login --get-login localhost:5443
podman logout --authfile ~/registry/auth.json --all
```

The pull after `podman logout` fails with `authentication required`. The first `--get-login` says `not logged into localhost:5443`, because the login went to another file; the second finds `pilot` in that file.

## Common pitfalls

> [!WARNING]
> - The folder name in `certs.d` must be the registry part of the image name exactly, here `localhost:5443`.
> - A file in `certs.d` must end in `.crt` to count as a certificate authority.
> - `$XDG_RUNTIME_DIR/containers/auth.json` is emptied when the machine restarts. Pass `--authfile` for a login that must stay.
> - `auth.json` holds your password, only encoded. Never copy it into an image or a repository.
