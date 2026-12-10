# Log In And Credentials

A private registry stores images that not everyone may see. Before it lets you pull or push, it asks for a user name and a password. Podman sends them for you after you log in once. This part shows how to log in safely, where Podman keeps the login, and how to remove it again.

The registry in your playground runs on `localhost:5443` and uses HTTPS with a certificate from a private certificate authority. Run these two commands first, so that Podman trusts that certificate; without them the login stops with a certificate error:

```sh
mkdir -p ~/.config/containers/certs.d/localhost:5443
cp ~/registry/ca.crt ~/.config/containers/certs.d/localhost:5443/ca.crt
```

## Log in without showing the password

`podman login` sends a user name and a password to a registry. When the registry accepts them, Podman stores them for later pulls and pushes. You can pass the password with `-p`, but then it shows up in the process list and in your shell history. The flag `--password-stdin` reads the password from standard input instead, here from a file:

```sh
podman login -u pilot --password-stdin localhost:5443 < ~/registry/password.txt
```

```console
Login Succeeded!
```

To check a login later, `podman login --get-login` prints the user name that is stored for a registry. For a registry with no stored login, it prints an error and exits with code 125:

```sh
podman login --get-login localhost:5443
podman login --get-login quay.io
```

```console
pilot
Error: not logged into quay.io
```

## Where the login lives

Podman stores logins in an auth file, a JSON file named `auth.json`. For a rootless user on Linux, the default file is `$XDG_RUNTIME_DIR/containers/auth.json`. The variable `XDG_RUNTIME_DIR` points to a folder in memory, such as `/run/user/1000`, so the login is gone after the machine restarts. Look at the file:

```sh
cat "$XDG_RUNTIME_DIR/containers/auth.json"
```

```console
{
	"auths": {
		"localhost:5443": {
			"auth": "cGlsb3Q6b3JiaXQtMTQzLXBhc3M="
		}
	}
}
```

The `auth` value is not encrypted. It is the text `user:password` encoded in base64, and anyone can decode it:

```sh
echo cGlsb3Q6b3JiaXQtMTQzLXBhc3M= | base64 -d
```

```console
pilot:orbit-143-pass
```

So the auth file is a password file. Podman creates it with the mode `-rw-------`, which lets only you read it. Never copy it into an image, a Git repository or a shared folder. A credential helper is the safer choice on a desktop: the `credHelpers` section of the auth file names a small program, such as `docker-credential-secretservice`, that keeps the password in the secret store of the system instead.

When Podman needs a login and the default file has none, it also reads `~/.config/containers/auth.json`, then `~/.docker/config.json` and `~/.dockercfg`. That is why a login you made with Docker can still work with Podman.

## Choose another auth file

A login that must survive a restart, or a script that needs its own login, can use another file. The option `--authfile` sets the file for one command. The environment variable `REGISTRY_AUTH_FILE` sets it for every Podman command that runs with that variable:

```sh
podman login --authfile ~/registry/auth.json -u pilot --password-stdin localhost:5443 < ~/registry/password.txt
podman login --get-login localhost:5443
REGISTRY_AUTH_FILE=~/registry/auth.json podman login --get-login localhost:5443
```

Run this after `podman logout localhost:5443`, and the first `--get-login` prints `Error: not logged into localhost:5443`, because it reads the default file. The second one prints `pilot`, because it reads the file you chose.

## Log out

`podman logout` deletes the stored login for one registry. With `--all`, it deletes the logins for every registry in the auth file. Both take `--authfile` too:

```sh
podman logout localhost:5443
podman logout --authfile ~/registry/auth.json --all
```

```console
Removed login credentials for localhost:5443
Removed login credentials for all registries
```

After the logout, the registry refuses you again. A push or a pull now stops with an error that ends in `authentication required`.

You can now log in without leaking the password, find the auth file and remove a login. One question is still open: why did the login need a certificate file first, and what does Podman check with it?

## Common pitfalls

> [!WARNING]
> - `-p` puts the password in the shell history and the process list. Use `--password-stdin`.
> - The default auth file in `$XDG_RUNTIME_DIR` is emptied when the machine restarts. Use `--authfile` for a login that must stay.
> - `auth.json` holds the password in base64, which anyone can decode. Treat the file as a secret.
> - A login is stored per registry, including the port: `localhost:5443` and `localhost:5000` are two different registries.
