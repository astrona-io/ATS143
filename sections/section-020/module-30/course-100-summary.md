# Summary

`podman login` checks a user name and password against a registry and stores them for later pulls and pushes. Give the password with `--password-stdin` from a file or a pipe, so that it never appears in the command line or the shell history. `podman login --get-login` prints the user you are logged in as, and `podman logout` removes the login for one registry, or for all registries with `--all`.

Podman keeps the login in an auth file. For a rootless user on Linux, the default is `$XDG_RUNTIME_DIR/containers/auth.json`, which lives in memory and is gone after a restart. `--authfile` or the environment variable `REGISTRY_AUTH_FILE` chooses another file. The `auth` value in the file is only base64 of `user:password`, so anyone who can read the file has the password. A credential helper can keep the password in a secret store instead.

With HTTPS, Podman verifies the registry certificate against the certificate authorities it trusts. A registry with a certificate from a private certificate authority fails with `x509: certificate signed by unknown authority`. To trust that authority for one registry, put its certificate in a `certs.d` folder named exactly like the registry, such as `localhost:5443`. The folder `~/.config/containers/certs.d` works for one user and `/etc/containers/certs.d` for the whole machine. A file ending in `.crt` is a certificate authority; a `.cert` and `.key` pair is a client certificate.

Key facts to remember:

- Use `--password-stdin`, never `-p`, in scripts.
- Protect `auth.json` like a password file and never copy it into an image.
- The `certs.d` folder name must match the registry part of the image name.
- `--tls-verify=false` and `insecure = true` switch off the check that the server is the real registry; keep them for test registries.

<!-- astrona:playground:destroy -->
