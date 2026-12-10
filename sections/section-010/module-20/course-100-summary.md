# Summary

A container keeps working while you look into it and change it. `podman logs` reads back the lines that conmon stored through the log driver, which is `journald` on Fedora. `--tail`, `--since`, `--until` and `-t` pick the lines you need, and `grep` finds the text. The lines stay until you remove the container, so they also tell you why a stopped container ended.

`podman exec` starts one more program inside a running container. `-u` chooses the user, `-w` the working folder and `-e` an environment variable for that one command. Its exit code is the code of the command, except for the three codes Podman keeps for itself: 125 when Podman fails, 126 when the command cannot run and 127 when it does not exist.

`podman attach` connects your terminal to the main program of a container instead of starting a new one. The detach keys, `ctrl-p,ctrl-q` by default and changed with `--detach-keys`, leave the program running. `exit` in an attached shell and Ctrl+C in a terminal attached to a server both end the main program, and the container stops.

`podman cp` copies files and folders between the host and a container, in both directions and also when the container has stopped. A container path starts with the container name and a colon. `podman diff` lists what was added, changed or deleted in the writable layer of the container. Everything in that layer disappears with `podman rm`.

Key facts:

- `--tail` limits the number of log lines; `-n` means `--names`.
- `-u`, `-w` and `-e` of `podman exec` apply to that one command only.
- The detach keys leave the main program running; `exit` stops it.
- A container path in `podman cp` starts with the container name and a colon.

<!-- astrona:playground:destroy -->
