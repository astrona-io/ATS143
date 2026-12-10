---
title: Why the solution works
order: 20
summary: Which Podman component applies the restart policy, which unit starts containers at boot, and how the kernel enforces the limits.
---
# Keep Containers Running And Limit Their Resources — Why It Works

`--restart always` stores the restart policy in the configuration of `beacon-143`, where `podman inspect` shows it in `.HostConfig.RestartPolicy.Name`. While the machine runs, conmon, the monitor process of the container, notices when nginx ends and runs Podman, which reads the policy and starts the container again. The policy does not react to `podman stop`, so a container you stop yourself stays stopped.

conmon does not survive a shutdown. After a boot, the user unit `podman-restart.service` runs `podman start --all --filter should-start-on-boot=true` and starts every container with the policy `always`. The unit lives in the systemd user session of `student`, so you enable it with `systemctl --user`. Lingering makes systemd start that session at boot, before anybody logs in. The lab checks the enabled unit and lingering instead of a real reboot.

`--memory 256m` and `--cpus 0.5` tell Podman to write the limits into the cgroup (control group) of `cargo-143`. The Linux kernel enforces them: it slows the container down when it wants more than half a processor, and its OOM (out of memory) killer ends it when it needs more than 256 MiB. Podman stores the limits as 268435456 bytes in `.HostConfig.Memory` and 500000000 billionths of a processor in `.HostConfig.NanoCpus`.

`podman update --memory 128m` writes the new limit into the cgroup of the running `probe-143` and into its configuration. The container keeps its ID and keeps running, which is why the grader can tell an update from a new container with the same name.
