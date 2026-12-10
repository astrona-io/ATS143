---
learning_objectives:
- Set environment variables from an env file and with -e, and know which value wins
- Run a container with the entrypoint and the command of its image
- Replace the entrypoint of an image with --entrypoint
---
# Prerequisites

You work in the terminal of the lab virtual machine as `student`. You need to know how to run a container in the background with `podman run -d`, read its output with `podman logs` and read its settings with `podman inspect --format`. You also need to know that an environment variable is a name with a text value that a program receives when it starts.
