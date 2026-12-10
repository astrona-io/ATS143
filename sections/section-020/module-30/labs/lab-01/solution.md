---
title: Terminal walkthrough
order: 10
summary: Trust the lab certificate authority in certs.d, log in as pilot with --password-stdin, then tag and push busybox with TLS verification on.
---
# Trust A Private Registry And Push With TLS Verification — Solution

You solve this lab with a `certs.d` folder, `podman login`, `podman tag` and `podman push`. Keep `astrona submit --watch` running in a second terminal: it grades the lab again and again while you work and records nothing. Each check below turns green as you finish its task.

## Step 1: look at the starting state

Try to log in before you change anything:

```sh
podman login -u pilot --password-stdin localhost:5443 < ~/registry-143/password.txt
```

The login fails with `x509: certificate signed by unknown authority`. Podman does not trust the certificate authority that signed the registry certificate yet. Every check fails at this point.

## Step 2: trust the certificate authority (check `ca-trusted`)

Create the folder for the registry, named exactly like the registry part of the image name, and copy the certificate authority file into it:

```sh
mkdir -p ~/.config/containers/certs.d/localhost:5443
cp ~/registry-143/ca.crt ~/.config/containers/certs.d/localhost:5443/ca.crt
```

The check `ca-trusted` passes.

## Step 3: log in as pilot (check `logged-in`)

Log in again and read the password from the file on standard input:

```sh
podman login -u pilot --password-stdin localhost:5443 < ~/registry-143/password.txt
podman login --get-login localhost:5443
```

The first command prints `Login Succeeded!` and the second prints `pilot`. The check `logged-in` passes.

## Step 4: tag and push busybox (check `pushed`)

Give busybox a name on the registry and push it:

```sh
podman tag docker.io/library/busybox:1.37.0 localhost:5443/tools/busybox-143:1.37.0
podman push localhost:5443/tools/busybox-143:1.37.0
```

The push uses the login from the auth file and verifies the registry certificate with the file from step 2. The check `pushed` passes, and all three checks are green.

## Step 5: submit

Run `astrona submit` once to record the result.
