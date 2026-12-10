---
title: Common mistakes
order: 30
summary: The mistakes the checks reject, with the symptom and the fix for each.
---
# Run A Compose Project And The Docker API With Podman — Common Mistakes

These are the mistakes that make a check fail, with what you see and how to fix it.

## The wrong project name

Symptom: `compose-up` fails with "No containers of the Compose project shop-143 exist", although containers run.

You ran `podman compose` from another folder with `-f`, so the project got another name. Run `podman compose down` there, then `cd ~/shop-143` and `podman compose up -d`.

## Starting in the foreground

Symptom: your terminal fills with log lines from both services; after Ctrl+C, `compose-up` fails.

Without `-d`, Compose stays attached and Ctrl+C stops the services. Run `podman compose up -d`.

## Turning on the root socket

Symptom: `api-socket` fails with "must be enabled for student".

`sudo systemctl enable --now podman.socket` turns on the root socket. Run `systemctl --user enable --now podman.socket` as `student`.

## Starting without enabling

Symptom: `api-socket` fails with "must be enabled", although `curl` answers `OK`.

`systemctl --user start podman.socket` lasts until the next restart. Run `systemctl --user enable podman.socket` as well.

## The alias typed at the prompt only

Symptom: `docker ps` works, but `docker-alias` fails.

An alias typed at the prompt is gone in the next shell. Add the line `alias docker=podman` to `~/.bashrc`. Spaces around `=` break the alias.
