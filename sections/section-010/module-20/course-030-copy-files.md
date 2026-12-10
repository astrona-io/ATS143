# Copy Files In And Out

A web page you wrote on the host must reach the web server in a container. A configuration file inside an image must reach your editor on the host. Typing the content through `podman exec` works for one short line, but not for a real file. `podman cp` copies files and folders between the host and a container, and `podman diff` shows which files changed inside it.

## Copy a file into a container

`podman cp` takes a source and a destination, like the `cp` command of Linux. A path inside a container starts with the container name and a colon, for example `beacon:/usr/share/nginx/html`. A path without a colon is on the host.

Start an nginx container named `beacon` and write a small page on the host:

```sh
podman run -d --name beacon -p 8080:80 docker.io/library/nginx:1.30.8-alpine
mkdir -p ~/beacon
echo '<h1>beacon online</h1>' > ~/beacon/status.html
```

Copy the page into the folder that nginx serves, then ask nginx for it:

```sh
podman cp ~/beacon/status.html beacon:/usr/share/nginx/html/status.html
curl -s http://localhost:8080/status.html
```

```text
<h1>beacon online</h1>
```

Podman wrote the file straight into the file system of the container, and nginx serves it at once. By default, `podman cp` makes the copied file belong to the main user of the container, so the programs inside it can read the file.

## Copy a file out of a container

The other direction swaps source and destination. The nginx image keeps its site configuration in `/etc/nginx/conf.d/default.conf`. Copy it to the host and look at the first lines:

```sh
podman cp beacon:/etc/nginx/conf.d/default.conf ~/beacon/default.conf
head -3 ~/beacon/default.conf
```

```text
server {
    listen       80;
    listen  [::]:80;
```

The file on the host is a normal file of `student`. You can read it, change it and copy it back into the container with `podman cp` again.

## Folders and stopped containers

`podman cp` also copies whole folders. The rules follow the `cp` command of Linux, and two of them matter most:

- If the destination does not exist, Podman creates it and fills it with the content of the source folder.
- If the source ends in `/.`, Podman copies only what is inside the folder, not the folder itself.

Copy the whole `conf.d` folder to a new folder on the host:

```sh
podman cp beacon:/etc/nginx/conf.d ~/beacon/conf.d
ls ~/beacon/conf.d
```

```text
default.conf
```

Unlike `podman exec`, `podman cp` also works on a container that has stopped. conmon and the main program do not need to run, because Podman reads and writes the file system of the container directly. That makes `podman cp` the tool for getting a log file or a core dump out of a container that has crashed.

![Diagram: podman cp copies files both ways between the host and the container, also when the container has stopped](images/copy-files.svg)

The drawing shows both directions of `podman cp` and the paths each one uses.

## See what changed with podman diff

After a few copies and exec commands, you may forget what you changed inside a container. A container stores its changes in its own writable layer, the part of its file system on top of the image. `podman diff` compares that layer with the image and lists each changed path with a letter in front: `A` for added, `C` for changed and `D` for deleted.

```sh
podman diff beacon
```

```text
C /etc/nginx/conf.d/default.conf
A /usr/share/nginx/html/status.html
A /run/nginx.pid
...
```

The output is shortened, and the order of the lines can differ. `status.html` is the page you copied in, so it shows `A`. `default.conf` shows `C` although you only copied it out: the start script of the nginx image edits that file when the container starts. `podman diff` is a quick way to check that a copy landed where you meant it to.

You can now move files and folders both ways between the host and a container, running or stopped, and check the result with `podman diff`. Together with logs, exec and attach, this covers the daily work inside a container. The changes live only in the writable layer of the container, so `podman rm` deletes them along with the container.

## Common pitfalls

> [!WARNING]
> - `podman cp status.html /usr/share/nginx/html/` copies on the host, because the destination has no `beacon:` in front. Name the container.
> - Copying a folder to a destination that already exists puts the folder inside it. Add `/.` to the source to copy only its content.
> - Changes made with `podman cp` disappear with `podman rm`. Keep the real copy of a file on the host.
> - `podman cp` does not reload the program in the container. nginx serves a new page at once, but a changed configuration needs a reload or a restart.
