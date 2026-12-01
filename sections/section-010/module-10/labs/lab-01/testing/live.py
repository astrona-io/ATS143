# Live checks for ats-143-lab-010-01-01. Runs inside testing/check.py.
# Every outcome first needs the container web-143, so the untouched lab fails.

IMAGE = 'docker.io/library/nginx:1.30.8-alpine'


def web():
    assert exists('container', 'web-143'), 'Missing container web-143'
    return inspect('container', 'web-143')


if wants('web-running'):
    data = web()
    assert data.get('State', {}).get('Running') is True, 'Container web-143 must be running'
    assert data.get('ImageName') == IMAGE, 'web-143 must run ' + IMAGE
    bindings = (data.get('HostConfig', {}).get('PortBindings') or {}).get('80/tcp') or []
    assert any(str(b.get('HostPort')) == '8143' for b in bindings), 'web-143 must publish host port 8143 to container port 80'

if wants('health-page'):
    data = web()
    assert data.get('State', {}).get('Running') is True, 'Container web-143 must be running'
    inside = podman('exec', 'web-143', 'cat', '/usr/share/nginx/html/health.txt', success=False)
    assert inside.returncode == 0, 'Missing /usr/share/nginx/html/health.txt inside web-143'
    page = command(['curl', '-fsS', '--max-time', '5', 'http://127.0.0.1:8143/health.txt'], success=False)
    assert page.returncode == 0, 'http://localhost:8143/health.txt does not answer'
    assert page.stdout.strip() == 'ready', 'health.txt must hold the word ready'

if wants('image-id'):
    data = web()
    answer = user_file('web-143/image-id.txt').strip()
    if answer.startswith('sha256:'):
        answer = answer[len('sha256:'):]
    assert answer == data.get('Image'), 'image-id.txt does not hold the full ID of the image web-143 runs from'

if wants('old-removed'):
    web()
    assert not exists('container', 'old-143'), 'The container old-143 still exists'
    assert exists('image', 'docker.io/library/busybox:1.37.0'), 'Keep the image busybox:1.37.0; remove only the container'
