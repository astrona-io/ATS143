# Summary

A restart policy tells Podman what to do when the main program of a container ends. You set it with `--restart` when you create the container. `no` is the default and never restarts. `on-failure` restarts only after a non-zero exit code, and `on-failure:3` stops after three restarts. `always` restarts after any exit. `unless-stopped` behaves like `always` while the machine runs. `podman inspect` shows the policy in `.HostConfig.RestartPolicy.Name` and the number of restarts in `.RestartCount`.

Podman has no daemon. conmon, the small monitor process of each container, notices that the main program ended and runs Podman, which applies the policy. A container you end yourself with `podman stop` or `podman kill` is never restarted. After a boot, the user unit `podman-restart.service` starts every container with `always`, and every container with `unless-stopped` that you did not stop. A rootless user enables it with `systemctl --user enable`, and lingering makes the user session start at boot. For a real service, a Quadlet unit that systemd runs is the better choice.

Limits keep one container from slowing down the whole machine. `--memory` sets the most memory a container may use, and `--cpus` sets how many processors it may use. Podman writes both into the cgroup of the container, and the Linux kernel enforces them. A rootless user can only set them when systemd delegates the `memory` and `cpu` controllers, which Fedora does by default. `podman inspect` shows the limits in `.HostConfig.Memory` in bytes and `.HostConfig.NanoCpus` in billionths of a processor, and `podman stats` shows the use next to the limit.

A CPU limit only slows a container down. When a container needs more memory than its limit, the kernel's OOM killer ends it: the container exits with code 137 and `.State.OOMKilled` is `true`. `podman update` changes the memory, CPU and restart settings of a container while it runs, without creating it again.

<!-- astrona:playground:destroy -->
