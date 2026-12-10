# Private Registries

A registry is a server that stores images and hands them out. Public registries let anyone pull, but a company registry usually wants two things before it talks to you. It wants to know who you are, so you log in with a user name and a password. And it uses HTTPS with a certificate that your machine may not trust yet, because a private certificate authority signed it.

This module shows how Podman handles both. You log in and see where Podman keeps your password. Then you make Podman trust a private certificate authority, so that it can verify the registry instead of switching the check off.

## What you will learn

After this module, you can:

- log in with `podman login`, give the password on standard input, check a login with `--get-login` and remove it with `podman logout`;
- find the auth file `auth.json`, choose another one with `--authfile` or `REGISTRY_AUTH_FILE`, and explain why the file must stay private;
- explain what TLS verification checks and why it fails with `certificate signed by unknown authority`;
- trust a private certificate authority for one registry with a `certs.d` folder, for one user or for the whole machine;
- explain why `--tls-verify=false` and `insecure = true` are only for test registries.

## How the module is laid out

You start with **Log In And Credentials**, where you log in, read the auth file and log out again. **TLS And Certificates** then explains the certificate check and how to trust a private certificate authority. A graded lab follows right after it.

## Before you start

You should know how to give an image a new name with `podman tag` and upload it with `podman push`. You should also know that the first part of an image name, such as `localhost:5443`, names the registry.

## Your playground

Your playground is a Fedora Linux 45 virtual machine with SELinux turned on and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The image `docker.io/library/busybox:1.37.0` is already stored for `student`. A private registry runs on `localhost:5443`. It uses HTTPS with a certificate from a private certificate authority and accepts only the user `pilot`. The certificate authority file is `~/registry/ca.crt`, and the password is in `~/registry/password.txt`. Start your playground now and keep it running while you read:

<!-- astrona:playground -->
