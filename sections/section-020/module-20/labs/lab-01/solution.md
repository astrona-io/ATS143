---
title: Terminal walkthrough
order: 10
summary: Read the exposed port and stop signal of nginx with podman image inspect, then the owner label and digest of the probe image with skopeo inspect, without pulling it.
---
# Read Image Settings Locally And On A Registry — Solution

You solve this lab with `podman image inspect` for the image in your store and `skopeo inspect` for the image on the registry. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List your images and confirm that the probe image is not among them, then create the answer directory:

```sh
podman images
podman images localhost:5000/tools/probe-143
mkdir -p ~/answers-143
```

The second command prints only the header line. Every check fails at this point, because no answer file exists yet.

## Step 2: save the exposed port (check `nginx-port`)

Read the exposed ports from the image configuration:

```sh
podman image inspect --format '{{.Config.ExposedPorts}}' docker.io/library/nginx:1.30.8-alpine
```

```text
map[80/tcp:{}]
```

The image exposes one port, `80/tcp`. Save it:

```sh
echo 80/tcp > ~/answers-143/nginx-port.txt
```

The check `nginx-port` passes.

## Step 3: save the stop signal (check `stop-signal`)

The field `.Config.StopSignal` holds one value, so you can save the output directly:

```sh
podman image inspect --format '{{.Config.StopSignal}}' docker.io/library/nginx:1.30.8-alpine > ~/answers-143/stop-signal.txt
cat ~/answers-143/stop-signal.txt
```

```text
SIGQUIT
```

The check `stop-signal` passes.

## Step 4: save the owner label without pulling (check `probe-owner`)

Ask the registry with skopeo. The registry speaks plain HTTP, so add `--tls-verify=false`. The label name contains dots, so use `index`:

```sh
skopeo inspect --tls-verify=false --format '{{index .Labels "io.astrona.owner"}}' docker://localhost:5000/tools/probe-143:2.1 > ~/answers-143/probe-owner.txt
cat ~/answers-143/probe-owner.txt
```

The file holds one word. The check `probe-owner` passes.

## Step 5: save the digest without pulling (check `probe-digest`)

Ask the registry for the manifest digest:

```sh
skopeo inspect --tls-verify=false --format '{{.Digest}}' docker://localhost:5000/tools/probe-143:2.1 > ~/answers-143/probe-digest.txt
cat ~/answers-143/probe-digest.txt
podman images localhost:5000/tools/probe-143
```

The file holds `sha256:` followed by 64 hexadecimal characters. `podman images` still prints only the header line, because skopeo stored nothing. The check `probe-digest` passes.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

```sh
astrona submit --watch
```
