# Live checks for ats-143-lab-030-01-01. Runs inside testing/check.py.
import re

PROJECT = 'shop-143'


def services():
    listing = podman('ps', '-a', '--filter', 'label=com.docker.compose.project=' + PROJECT, '--format', 'json')
    found = {}
    for container in json.loads(listing.stdout or '[]'):
        name = (container.get('Labels') or {}).get('com.docker.compose.service')
        if name:
            found[name] = container.get('State')
    return found


if wants('compose-up'):
    found = services()
    assert found, 'No containers of the Compose project shop-143 exist'
    for name in ('web', 'cache'):
        assert found.get(name) == 'running', f'The service {name} of shop-143 must be running'
    page = command(['curl', '-fsS', '--max-time', '5', 'http://127.0.0.1:8143/'], success=False)
    assert page.returncode == 0, 'The web service does not answer on port 8143'

if wants('api-socket'):
    enabled = as_user(['systemctl', '--user', 'is-enabled', 'podman.socket'], success=False).stdout.strip()
    assert enabled == 'enabled', 'podman.socket must be enabled for student'
    active = as_user(['systemctl', '--user', 'is-active', 'podman.socket'], success=False).stdout.strip()
    assert active == 'active', 'podman.socket must be active for student'
    uid = pwd.getpwnam(USER).pw_uid
    ping = as_user(['curl', '-fsS', '--max-time', '10', '--unix-socket', f'/run/user/{uid}/podman/podman.sock', 'http://d/_ping'], success=False)
    assert ping.returncode == 0 and ping.stdout.strip() == 'OK', 'The socket does not answer OK on /_ping'

if wants('docker-alias'):
    text = user_file('.bashrc')
    pattern = re.compile(r'''^\s*alias\s+docker=(['"]?)podman\1\s*(#.*)?$''')
    assert any(pattern.match(line) for line in text.splitlines()), '~/.bashrc does not define alias docker=podman'
