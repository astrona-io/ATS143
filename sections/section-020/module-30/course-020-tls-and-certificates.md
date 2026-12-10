# TLS And Certificates

When Podman talks to a registry over HTTPS, it does not only encrypt the traffic. It also checks that the server really is the registry in the image name. A company registry often has a certificate from its own private certificate authority, and Podman does not know that authority. This part shows what fails, how to trust the authority the right way, and why switching the check off is only for tests.

## What Podman verifies

TLS (Transport Layer Security) is the protocol under HTTPS. When Podman connects, the registry sends its certificate: a file that names the server, such as `localhost`, and is signed by a certificate authority. A certificate authority (CA) is a key that signs certificates for servers. Podman accepts the server only if the name matches and a certificate authority it trusts signed the certificate. The trusted authorities come from the system store, plus any extra ones you add for one registry.

Remove the extra trust from your playground and log in again:

```sh
rm -rf ~/.config/containers/certs.d/localhost:5443
podman login -u pilot --password-stdin localhost:5443 < ~/registry/password.txt
```

```console
Error: authenticating creds for "localhost:5443": pinging container registry localhost:5443: Get "https://localhost:5443/v2/": tls: failed to verify certificate: x509: certificate signed by unknown authority
```

The registry is fine. Podman stops because no trusted certificate authority signed its certificate, so it cannot tell the real registry from a server that only claims to be it.

## Trust a private certificate authority

The fix is to give Podman the certificate of the private certificate authority, and only for this registry. Podman reads a `certs.d` folder that holds one sub-folder per registry. The sub-folder name is the registry part of the image name, including the port, so here it is `localhost:5443`:

```sh
mkdir -p ~/.config/containers/certs.d/localhost:5443
cp ~/registry/ca.crt ~/.config/containers/certs.d/localhost:5443/ca.crt
podman login -u pilot --password-stdin localhost:5443 < ~/registry/password.txt
```

```console
Login Succeeded!
```

![Diagram: Podman connects to localhost:5443, receives the registry certificate signed by the lab CA, and accepts it because certs.d/localhost:5443/ca.crt holds that CA; without the file the check fails with unknown authority](images/tls-trust.svg)

Podman looks in two `certs.d` folders. `~/.config/containers/certs.d` works for your user only and needs no root rights. `/etc/containers/certs.d` works for every user on the machine and for `sudo podman`; you need root to write there. In a registry folder, Podman reads every file by its ending:

- a file ending in `.crt` is a certificate authority to trust;
- a file ending in `.cert` is a client certificate, which proves to the registry who you are;
- a file ending in `.key` is the private key of the client certificate with the same name, such as `client.cert` and `client.key`.

Most registries only need the `.crt` file. The client certificate pair is for registries that ask for a certificate instead of, or next to, a password.

Now push an image with the check still on. Give busybox a name on the registry and push it:

```sh
podman tag docker.io/library/busybox:1.37.0 localhost:5443/tools/busybox:1.37.0
podman push localhost:5443/tools/busybox:1.37.0
```

The push uses the login from the auth file and verifies the certificate on every connection.

## Why not switch the check off

You may have seen `--tls-verify=false`, or `insecure = true` for a registry in `registries.conf`. Both make Podman skip the certificate check, and both also allow plain HTTP. With them, the login above works without any `certs.d` file. But Podman then sends your password to any server that answers on that address, and it accepts any image that server returns.

That is acceptable for a throw-away test registry on your own machine that has no TLS at all. For a registry with a real or a private certificate, trust its certificate authority instead. The fix takes two commands and keeps the protection on.

You can now read a certificate error, trust a private certificate authority for one registry, and push with TLS verification on. Together with a stored login, that is everything Podman needs to work with a private registry.

## Common pitfalls

> [!WARNING]
> - The folder name in `certs.d` must match the registry exactly, including the port: `localhost:5443`, not `localhost` or `127.0.0.1:5443`.
> - A certificate authority file must end in `.crt`. A file named `ca.pem` is not read.
> - `~/.config/containers/certs.d` does not help `sudo podman`. Root uses `/etc/containers/certs.d`.
> - `--tls-verify=false` hides the problem instead of fixing it. Use it only on a test registry.
