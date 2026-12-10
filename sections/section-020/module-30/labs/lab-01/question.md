# Trust A Private Registry And Push With TLS Verification

You work as `student` on a Fedora 45 machine with Podman installed. The crew of the `beacon` project keeps its images in a private registry on `localhost:5443`. The registry uses HTTPS with a certificate from the crew's own certificate authority and accepts only the user `pilot`. The certificate authority file is `~/registry-143/ca.crt`, and the password of `pilot` is in `~/registry-143/password.txt`. The image `docker.io/library/busybox:1.37.0` is in your store.

1. Make rootless Podman trust the certificate authority for `localhost:5443` only, with the file `~/.config/containers/certs.d/localhost:5443/ca.crt`.
2. Log in to `localhost:5443` as `pilot`, in the default auth file.
3. Push `docker.io/library/busybox:1.37.0` to the registry as `localhost:5443/tools/busybox-143:1.37.0`.

Done when the certificate authority file is in place, `podman login --get-login localhost:5443` prints `pilot`, and the registry holds `tools/busybox-143:1.37.0`. Work as `student`, not as root. Keep TLS verification on: no `registries.conf` file may name `localhost:5443`. Keep the image `docker.io/library/busybox:1.37.0`.
