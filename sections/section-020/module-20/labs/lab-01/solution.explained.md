---
title: Why it works
order: 20
summary: Where each value lives in the image, which tool reads it and why skopeo leaves the container store unchanged.
---
# Read Image Settings Locally And On A Registry — Why It Works

This page explains where each answer comes from and what the checks read back.

## The port and the stop signal

Both values live in the image configuration, the small JSON document that comes with every image. When you pulled nginx, Podman saved that configuration in your store. `podman image inspect` reads it from the store, and `--format` takes a Go template that prints one field. `.Config.ExposedPorts` is a map of port names, so Podman prints it as `map[80/tcp:{}]`; the port name is `80/tcp`. `.Config.StopSignal` is a plain string, so the output is the value itself.

The checks read the same two fields from the image in your store and compare them with your files. They accept `80` as well as `80/tcp`.

## The label and the digest

The probe image exists only on the registry. `skopeo inspect` asks the registry for the manifest and the image configuration and prints a summary. `Labels` comes from the configuration. `Digest` is the SHA-256 hash of the manifest, the value that also appears after `@` in a name such as `localhost:5000/tools/probe-143@sha256:...`. Skopeo has no container store of its own, so it saves neither the manifest nor any layer.

`--tls-verify=false` tells skopeo to use plain HTTP and skip the certificate check. The registry on `localhost:5000` has no certificate. The lab machine also marks it as insecure in `/etc/containers/registries.conf.d/`, so skopeo works without the flag there too.

## What the checks read

The checks run `skopeo inspect` as root against the same registry and compare the label and the digest with your files. They also list the images of `student` and of root. If `localhost:5000/tools/probe-143:2.1` is in either store, both probe checks fail, because the task was to read it without pulling.
