# Live checks for ats-143-lab-010-02-01. Runs inside testing/check.py.
# Each outcome first needs the file or object the learner creates, so the
# untouched lab fails every check.


def running(name):
    assert exists('container', name), 'Missing container ' + name
    data = inspect('container', name)
    assert data.get('State', {}).get('Running') is True, 'Container ' + name + ' must be running'
    return data


def inside(path):
    result = podman('exec', 'beacon-143', 'cat', path, success=False)
    assert result.returncode == 0, 'Missing ' + path + ' inside beacon-143'
    return result.stdout


if wants('status-page'):
    running('beacon-143')
    page = inside('/usr/share/nginx/html/status.html')
    host = user_file('beacon-143/status.html')
    assert host.strip(), '~/beacon-143/status.html is empty'
    assert page == host, 'status.html inside beacon-143 differs from ~/beacon-143/status.html'
    served = command(['curl', '-fsS', '--max-time', '5', 'http://127.0.0.1:8243/status.html'], success=False)
    assert served.returncode == 0, 'http://localhost:8243/status.html does not answer'
    assert served.stdout == host, 'http://localhost:8243/status.html does not serve ~/beacon-143/status.html'

if wants('default-conf'):
    running('beacon-143')
    copied = user_file('beacon-143/default.conf')
    original = inside('/etc/nginx/conf.d/default.conf')
    assert original.strip(), '/etc/nginx/conf.d/default.conf inside beacon-143 is empty'
    assert copied == original, '~/beacon-143/default.conf differs from /etc/nginx/conf.d/default.conf in beacon-143'

if wants('error-lines'):
    saved = user_file('probe-143/errors.log')
    assert exists('container', 'probe-143'), 'Missing container probe-143; keep it'
    logs = podman('logs', 'probe-143', success=False)
    assert logs.returncode == 0, 'podman logs probe-143 failed'
    expected = [line for line in (logs.stdout + logs.stderr).splitlines() if 'ERROR' in line]
    assert expected, 'probe-143 has no ERROR lines in its logs'
    lines = [line for line in saved.splitlines() if line.strip()]
    assert not any('ERROR' not in line for line in lines), 'errors.log holds lines without ERROR'
    assert sorted(lines) == sorted(expected), 'errors.log must hold every ERROR line of probe-143, each once'

if wants('handover'):
    running('beacon-143')
    owner = podman('exec', 'beacon-143', 'stat', '-c', '%U', '/tmp/handover.txt', success=False)
    assert owner.returncode == 0, 'Missing /tmp/handover.txt inside beacon-143'
    assert owner.stdout.strip() == 'nginx', '/tmp/handover.txt must belong to nginx, not ' + owner.stdout.strip()
