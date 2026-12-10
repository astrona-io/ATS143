---
title: Common mistakes
order: 30
summary: The mistakes the graders reject, with the symptom and the fix.
---
# Keep Containers Running And Limit Their Resources — Common Mistakes

**The policy is missing on beacon-143.** `podman start` and `podman restart` do not set a policy, and `.HostConfig.RestartPolicy.Name` stays `no`. Set it with `podman update --restart always beacon-143`, or remove the container and run it again with `--restart always`.

**The unit is enabled for root.** `sudo systemctl enable podman-restart.service` enables the system unit of root, which starts only the containers of root. The check `restart-on-boot` reads the user session of `student`. Run `systemctl --user enable podman-restart.service` as `student`.

**The limit has no unit.** `--memory 256` means 256 bytes, and the container fails to start with the error `the memory limit could be too low`. Write `--memory 256m`.

**The CPU limit is a percent.** `--cpus 50` sets a limit of fifty processors, which limits nothing on a machine with two, and `.HostConfig.NanoCpus` shows 50000000000. Half of one processor is `--cpus 0.5`.

**probe-143 was created again.** Removing `probe-143` and running a new container with `--memory 128m` gives the right limit, but a new container ID, and the check `probe-memory` fails. The task asks you to change the running container: use `podman update --memory 128m probe-143`. If you already removed it, reset the lab.
