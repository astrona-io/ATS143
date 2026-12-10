# Summary

A container starts with a list of environment variables. The image stores some of them, which `podman image inspect --format '{{.Config.Env}}'` shows, and Podman adds `container=podman`, `HOME` and `HOSTNAME`. `-e NAME=value` adds or replaces one variable, and `-e NAME` without a value copies it from your own shell. `--env-file` reads many variables from a file with one `NAME=value` per line; it skips empty lines and lines that start with `#`, and it keeps quotes and spaces as part of the value.

When the same name comes from several places, Podman applies the image first, then the env files in order, then the `-e` options, and the last one wins. The final list is fixed when Podman creates the container. `podman exec <container> env` shows it from inside, and `podman inspect --format '{{.Config.Env}}'` shows it from the container configuration, also after the container stopped. Every value is plain text there, so passwords do not belong in `-e` or an env file on a shared machine.

The start command of an image has two fields. The entrypoint is the program that runs first, and the command holds its default arguments; `podman image inspect --format '{{.Config.Entrypoint}} {{.Config.Cmd}}'` shows both. The nginx image runs `/docker-entrypoint.sh` with the command `nginx -g "daemon off;"`, and busybox has no entrypoint and the command `sh`. A list that starts with `/bin/sh -c` comes from the shell form in a Containerfile.

Words after the image name replace the command and keep the entrypoint. `--entrypoint` replaces the entrypoint and clears the command, so the words after the image name become its only arguments. An entrypoint script often reads environment variables, as `/docker-entrypoint.sh` does with `NGINX_ENTRYPOINT_QUIET_LOGS`, so both ideas work together.

<!-- astrona:playground:destroy -->
