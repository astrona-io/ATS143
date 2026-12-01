# Summary

`podman run` creates and starts a container from an image. `-d` runs it in the background and prints its ID, `--name` gives it a name, and `-p 8080:80` publishes container port 80 on host port 8080. Without `-d`, your terminal stays attached until the program ends; `-it` gives you an interactive shell, and `--rm` removes the container when it ends. Words after the image name replace the default command of the image.

`podman ps` lists running containers, and `podman ps -a` lists stopped ones too. `podman logs` prints the saved output of a container, also after it stopped; `--tail` and `-f` limit and follow it. `podman exec` runs one more program inside a running container. `podman inspect` prints the settings and the state, and `--format` picks single fields such as `{{.State.Status}}` or `{{.Image}}`. `podman top` lists the processes inside a container, and `podman stats` shows their resource use.

`podman stop` ends the main program and leaves the container in the state `Exited`. `podman start` starts it again with the same settings. `podman rm` removes a stopped container, and `podman rm -f` removes a running one. The image stays in your store.

Key facts to remember:

- Options come before the image name; words after it are the command.
- A rootless container publishes host ports of 1024 and higher.
- A container name must be unique, also among stopped containers.
- Removing a container does not remove its image.

<!-- astrona:playground:destroy -->
