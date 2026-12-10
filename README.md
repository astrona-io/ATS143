<p align="center">
  <a href="https://astrona.io/courses/podman">
    <img src="https://astrona.io/courses/podman/domains/ATS143.svg" alt="ATS143: Containers And Images, part of the Podman Fundamentals course on Astrona" width="100%">
  </a>
</p>

# Podman Fundamentals - Containers And Images (ATS143)

Learn to run containers, work with images and registries, bring your Docker habits along and clean up safely. This course is the second domain of Podman Fundamentals, the Astrona training path ATP027, and is 20% of the path. It is an Astrona course, not a certification.

You read how each idea works, try it in your own playground, and then prove it in a graded lab. Take the course on [Astrona](https://astrona.io/courses/podman).

## What you will learn

### Running Containers

**Running containers.** Run, list, inspect, stop, start and remove containers, and read their logs, processes and resource use.

- Run And List Containers
- Look Inside A Container
- Stop, Start And Remove

**Working inside containers.** Filter logs, run commands as another user with `podman exec`, attach and detach, and copy files with `podman cp`.

- Logs And Exec In Depth
- Attach And Detach
- Copy Files In And Out

**Environment, entrypoint and command.** Set environment variables with `-e` and `--env-file`, and read and replace the entrypoint and command of an image.

- Environment Variables
- Entrypoint And Command

**Restart policies and resource limits.** Keep containers running with `--restart` and `podman-restart.service`, and limit memory and CPU with `--memory` and `--cpus`.

- Restart Policies
- Memory And CPU Limits

### Images And Registries

**Images and registries.** Fully qualified and short image names, `registries.conf`, and pulling, tagging, pushing and removing images.

- Image Names And Short Names
- Tag, Push And Remove

**Look inside an image.** Read settings, layers and digests with `podman image inspect` and `podman history`, and read registry images with `skopeo inspect` without pulling them.

- Image Inspect And History
- Inspect Without Pulling

**Private registries.** Log in with `podman login`, find `auth.json`, and trust a private certificate authority with `certs.d`.

- Log In And Credentials
- TLS And Certificates

**Save, load and multi-arch manifests.** Move images as archives with `podman save` and `podman load`, and push a manifest list with `podman manifest`.

- Save And Load Images
- Multi-Arch Manifests

### Docker And Housekeeping

**Coming from Docker.** Keep your Docker habits with an alias, run Compose files with `podman compose`, serve the Docker-compatible API from `podman.socket` and choose the compose provider.

- Docker Habits In Podman
- Compose Files With Podman
- The Docker-Compatible API Socket
- Choose A Compose Provider

**Cleaning up.** Measure disk use with `podman system df`, free space with the prune commands without losing work, and know what `podman system reset` deletes.

- Where The Space Goes
- Prune Safely
- Reset Everything

## How the course works

- **Reading pages** explain one idea at a time, with real commands and output.
- **Playgrounds** are private, ungraded Fedora Linux virtual machines (QEMU) with SELinux enforcing, for following along as the normal user `student`.
- **Labs** give you a short task in a fresh virtual machine and grade the result.
- **Knowledge checks** close each module with a short quiz, and a final quiz closes the course.

You start playgrounds and labs with the `astrona` CLI. Linux is the default host; on macOS and Windows, Podman runs inside a Linux virtual machine that `podman machine` manages.

## Contributing

Found a mistake or want to improve something? See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Created by Astrona.io. Course content is licensed under [CC BY-NC-SA 4.0](LICENSE-CONTENT), and code under [AGPL v3](LICENSE). See [NOTICE](NOTICE) for details.
