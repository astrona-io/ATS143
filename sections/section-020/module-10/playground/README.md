# Images And Registries Playground

This ungraded environment is a Fedora 45 virtual machine with SELinux enforcing and the pinned Podman 6.1.3. The learner works as `student`, who has a systemd user session and `quay.io/podman/hello:latest` and `docker.io/library/busybox:1.37.0` preloaded in the rootless store. A registry runs as a root container on `localhost:5000`, marked insecure in `/etc/containers/registries.conf.d/50-lab-registry.conf`. The guide in `docs/overview.md` holds a complete exercise. The configuration has no submission or grading fields. Runtime verification is pending.
