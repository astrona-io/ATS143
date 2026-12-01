---
title: Terminal walkthrough
order: 10
summary: Start the Compose project with podman compose up -d, enable podman.socket for your user and add alias docker=podman to ~/.bashrc.
---
# Run A Compose Project And The Docker API With Podman — Solution

You solve this lab with `podman compose`, `systemctl --user` and one line in `~/.bashrc`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Read the Compose file and check that nothing runs yet:

```sh
cat ~/shop-143/compose.yaml
podman ps -a
systemctl --user is-active podman.socket
```

`podman ps -a` lists no containers, and `systemctl` prints `inactive`. Every check fails at this point.

## Step 2: start the Compose project (check `compose-up`)

Go to the project folder, so the project gets the folder name `shop-143`, and start it in the background:

```sh
cd ~/shop-143
podman compose up -d
podman compose ps
curl -s http://localhost:8143 | grep title
```

`podman compose ps` lists `shop-143_web_1` and `shop-143_cache_1` with the status `Up`, and `curl` prints `<title>Welcome to nginx!</title>`. The check `compose-up` passes.

## Step 3: turn on the API socket (check `api-socket`)

Enable the socket in your own user session, without `sudo`, and ask it for a ping:

```sh
systemctl --user enable --now podman.socket
curl -s --unix-socket "$XDG_RUNTIME_DIR/podman/podman.sock" http://d/_ping
```

```text
OK
```

The check `api-socket` passes.

## Step 4: add the docker alias (check `docker-alias`)

Append the alias to `~/.bashrc` and load it into the current shell:

```sh
echo 'alias docker=podman' >> ~/.bashrc
source ~/.bashrc
type docker
```

```text
docker is aliased to `podman'
```

The check `docker-alias` passes.

## Step 5: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

```sh
astrona submit --watch
```
