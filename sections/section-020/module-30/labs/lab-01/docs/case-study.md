---
learning_objectives:
- Trust a private certificate authority for one registry with certs.d
- Log in to a registry with a password from standard input
- Push an image to a private registry with TLS verification on
---
# Starting Environment

The machine is a Fedora Linux 45 virtual machine with SELinux in enforcing mode and Podman 6.1.3 installed. You are logged in as `student`, a normal user. The image `docker.io/library/busybox:1.37.0` is in the container store of `student`. A private registry runs on `localhost:5443` with HTTPS and a login for the user `pilot`. Its certificate was signed by a private certificate authority, whose certificate is in `~/registry-143/ca.crt`. The password of `pilot` is in `~/registry-143/password.txt`. Podman does not trust the certificate authority yet, `student` is not logged in to any registry, and the registry holds no images.
