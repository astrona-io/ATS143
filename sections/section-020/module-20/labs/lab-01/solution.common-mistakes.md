---
title: Common mistakes
order: 30
summary: The mistakes the checks reject, with the symptom and the fix for each.
---
# Read Image Settings Locally And On A Registry — Common Mistakes

These are the mistakes that make a check fail, with what you see and how to fix it.

## The whole map instead of the port

Symptom: `nginx-port` fails although the file mentions port 80.

The file holds `map[80/tcp:{}]`, the raw output of `{{.Config.ExposedPorts}}`. Write only the port name: `echo 80/tcp > ~/answers-143/nginx-port.txt`.

## A shortened signal name

Symptom: `stop-signal` fails although the file holds `QUIT`.

The check compares the file with the exact value in the image, `SIGQUIT`. Save the output of `podman image inspect --format '{{.Config.StopSignal}}'` directly.

## The probe image was pulled

Symptom: `probe-owner` and `probe-digest` both fail with a message that the image was pulled.

`podman pull localhost:5000/tools/probe-143:2.1` puts the image in your store. Remove it with `podman rmi localhost:5000/tools/probe-143:2.1` and read the values with `skopeo inspect` instead. If you pulled it with `sudo`, remove it with `sudo podman rmi`.

## The label name with dots

Symptom: skopeo prints `<no value>`, and `probe-owner` fails.

`{{.Labels.io.astrona.owner}}` reads the dots as deeper fields. Write `{{index .Labels "io.astrona.owner"}}`.

## The transport is missing

Symptom: skopeo stops with `unknown transport`, and the answer file is empty.

Skopeo needs the `docker://` prefix for an image on a registry. Write `docker://localhost:5000/tools/probe-143:2.1`.

## The image ID instead of the digest

Symptom: `probe-digest` fails although the file holds a `sha256:` value.

The `config` digest in `skopeo inspect --raw` is the image ID, not the manifest digest. Save `{{.Digest}}` from `skopeo inspect`.
