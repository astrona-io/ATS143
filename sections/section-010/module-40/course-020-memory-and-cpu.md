# Memory And CPU Limits

By default, a container may use all the memory and all the processor time of the machine. A program with a memory leak, or a busy database, can then slow down every other container and the machine itself. Podman lets you set a limit for each container. This part sets a memory limit and a CPU (central processing unit, the processor) limit, reads them back, shows what happens when a container hits its memory limit, and changes a limit while the container runs.

## Who enforces a limit

Podman does not count memory itself. The Linux kernel does, with **cgroups** (control groups): a kernel feature that groups processes and limits the resources the group may use. Podman puts every container in its own cgroup and writes the limits into it. The kernel then enforces them, and Podman is not involved while the container runs.

A rootless user may only set limits for the controllers that systemd hands over, or **delegates**, to the user. A **controller** is the part of cgroups that manages one resource, such as `memory` or `cpu`. On Fedora, systemd delegates them by default. Check the list for your own user:

```sh
cat /sys/fs/cgroup/user.slice/user-$(id -u).slice/user@$(id -u).service/cgroup.controllers
```

The list must contain `cpu` and `memory`, for example `cpu io memory pids`. When a controller is missing, Podman cannot set the matching limit for a rootless container.

## Set a limit at the start

The option `--memory` (short `-m`) sets the most memory the container may use. It takes a number with a unit: `b`, `k`, `m` or `g`. The option `--cpus` sets how many processors the container may use in total; `0.5` means half of one processor. This command starts a valkey database with both limits:

```sh
podman run -d --name cargo --memory 256m --cpus 0.5 docker.io/valkey/valkey:9.2.1-alpine
```

Podman stores the limits in the configuration of the container. `.HostConfig.Memory` holds the memory limit in bytes, and `.HostConfig.NanoCpus` holds the CPU limit in billionths of a processor:

```sh
podman inspect --format '{{.HostConfig.Memory}} {{.HostConfig.MemorySwap}} {{.HostConfig.NanoCpus}}' cargo
```

```text
268435456 536870912 500000000
```

256 MiB is 268435456 bytes, and 500000000 billionths is half a processor. The middle number is **swap**: disk space the kernel uses as extra memory. `.HostConfig.MemorySwap` holds the limit for memory and swap together. When you set only `--memory`, Podman sets it to double the memory limit. Set `--memory-swap` to the same value as `--memory` to allow no swap at all. A container without limits shows `0` in both `.HostConfig.Memory` and `.HostConfig.NanoCpus`.

## Watch the use

The command `podman stats` shows how much a container uses right now. With `--no-stream`, it prints one line and ends:

```sh
podman stats --no-stream --format 'table {{.Name}} {{.CPUPerc}} {{.MemUsage}}' cargo
```

```text
NAME        CPU %       MEM USAGE / LIMIT
cargo       0.83%       3.473MB / 268.4MB
```

The column `MEM USAGE / LIMIT` shows the use and the limit, in megabytes of 1,000,000 bytes, so 268435456 bytes show as `268.4MB`. This output comes from a test machine, so your numbers differ. Without `--memory`, the limit column shows the total memory of the machine.

## When a container hits the memory limit

A CPU limit only slows a container down. A memory limit is stricter: when the processes in the container need more memory than the limit allows, the kernel ends one of them. This is the **OOM killer** (out of memory killer). The busybox command below reads 100 MB into memory with a limit of 32 MB:

```sh
podman run --name probe-oom --memory 32m docker.io/library/busybox:1.37.0 sh -c 'head -c 100m /dev/zero | tail'
podman inspect --format '{{.State.ExitCode}} {{.State.OOMKilled}}' probe-oom
```

```text
Killed
137 true
```

The shell prints `Killed`, and the container exits with code 137. That is 128 plus 9, the number of the signal `SIGKILL` that the kernel sent. `.State.OOMKilled` is `true`, so you know the memory limit was the reason, not a crash of the program.

![Diagram: Podman writes the limits of the container into its cgroup; the kernel enforces them; a CPU limit slows the container, a memory limit ends it with exit code 137](images/limits-flow.svg)

The drawing shows that Podman only writes the limits and the kernel enforces them.

## Change a limit while the container runs

You do not need to recreate a container to change its limits. The command `podman update` writes new limits into the cgroup of a running container. It takes `--memory`, `--memory-swap`, `--cpus` and also `--restart`:

```sh
podman update --memory 128m cargo
podman inspect --format '{{.HostConfig.Memory}}' cargo
```

```text
134217728
```

The new limit is 128 MiB. Make sure the container uses less memory than the new limit, or the kernel ends it at once.

You can now cap the memory and processor time of a container, see the caps in `podman inspect` and `podman stats`, and change them without a restart. Together with a restart policy, this keeps one container running without harming the others on the same machine.

## Common pitfalls

> [!WARNING]
> - `--memory 256` without a unit means 256 bytes. Always add `m` or `g`.
> - `--memory-swap` must not be smaller than `--memory`, or the container fails to start. `-1` means unlimited swap.
> - `--cpus` cannot be used together with `--cpu-period` or `--cpu-quota`. Use one way only.
> - Exit code 137 alone does not prove an out of memory kill; `podman kill` also gives 137. Check `.State.OOMKilled`.
> - A rootless limit fails when systemd does not delegate the `memory` or `cpu` controller to your user. Check `cgroup.controllers` first.
