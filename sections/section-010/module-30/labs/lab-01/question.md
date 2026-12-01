# Run A Compose Project And The Docker API With Podman

You work as `student` on a Fedora 45 machine with Podman and `podman-compose` installed, and no Docker. A team moves from Docker to Podman. Their Compose file is `~/shop-143/compose.yaml`, and its images are in your store.

1. Start every service of `~/shop-143/compose.yaml` in the background with `podman compose`, as the project `shop-143`.
2. Turn on the Docker-compatible API socket of Podman for `student`, so that it answers now and after every restart.
3. Make the command `docker` run `podman` in every new interactive shell of `student`, with an alias in `~/.bashrc`.

Done when the services `web` and `cache` run and the web service answers on port `8143`, the user socket answers `OK` on `/_ping`, and `~/.bashrc` holds the alias. Work as `student`, not as root, and do not change `compose.yaml`.
