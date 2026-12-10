---
title: Terminal walkthrough
order: 10
summary: Copy a page into beacon-143 and its configuration out with podman cp, save the ERROR lines of probe-143 and create a file as nginx with podman exec -u.
---
# Copy Files, Filter Logs And Exec As Another User — Solution

You solve this lab with `podman cp`, `podman logs` with `grep`, and `podman exec -u`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

List the containers, the page on the host and the log of `probe-143`:

```sh
podman ps
ls ~/beacon-143
podman logs probe-143
```

`podman ps` shows `beacon-143` and `probe-143`, both `Up`. `~/beacon-143` holds only `status.html`. The log of `probe-143` has five lines:

```text
INFO probe-143 started
ERROR sensor 7 offline
INFO retry 1
ERROR sensor 9 offline
INFO waiting
```

Every check fails at this point.

## Step 2: copy the page into the container (check `status-page`)

nginx serves the folder `/usr/share/nginx/html`. Copy the page there and ask nginx for it:

```sh
podman cp ~/beacon-143/status.html beacon-143:/usr/share/nginx/html/status.html
curl -s http://localhost:8243/status.html
```

```text
<h1>beacon-143 online</h1>
```

The check `status-page` passes.

## Step 3: copy the configuration out (check `default-conf`)

Put the container path first and the host path second:

```sh
podman cp beacon-143:/etc/nginx/conf.d/default.conf ~/beacon-143/default.conf
head -1 ~/beacon-143/default.conf
```

```text
server {
```

The check `default-conf` passes.

## Step 4: save the ERROR lines (check `error-lines`)

Create the folder, then pass the log through `grep`. `2>&1` also sends the lines the program wrote to standard error through the pipe:

```sh
mkdir -p ~/probe-143
podman logs probe-143 2>&1 | grep ERROR > ~/probe-143/errors.log
cat ~/probe-143/errors.log
```

```text
ERROR sensor 7 offline
ERROR sensor 9 offline
```

The check `error-lines` passes.

## Step 5: create a file as nginx (check `handover`)

`-u nginx` runs the command as the user `nginx` inside the container, so `nginx` owns the new file:

```sh
podman exec -u nginx beacon-143 touch /tmp/handover.txt
podman exec beacon-143 stat -c '%U %n' /tmp/handover.txt
```

```text
nginx /tmp/handover.txt
```

The check `handover` passes.

## Step 6: submit

When `astrona submit --watch` shows every check passing, stop it and run `astrona submit`. This grades the lab for real, ends the attempt and removes the lab.

```sh
astrona submit --watch
```
