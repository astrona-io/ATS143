# Live checks for ats-143-lab-010-03-01. Runs inside testing/check.py.
# Every outcome first needs its own container, so the untouched lab fails.

BUSYBOX = 'docker.io/library/busybox:1.37.0'
NGINX = 'docker.io/library/nginx:1.30.8-alpine'


def container(name):
    assert exists('container', name), 'Missing container ' + name
    return inspect('container', name)


def as_list(value):
    if value is None:
        return []
    if isinstance(value, str):
        return [value] if value else []
    return list(value)


def environment(data):
    return as_list(data.get('Config', {}).get('Env'))


def log_text(name):
    result = podman('logs', name, success=False)
    return result.stdout + result.stderr


if wants('cargo-env'):
    data = container('cargo-143')
    assert data.get('State', {}).get('Running') is True, 'Container cargo-143 must be running'
    assert data.get('ImageName') == BUSYBOX, 'cargo-143 must run ' + BUSYBOX
    assert as_list(data.get('Config', {}).get('Cmd')) == ['sleep', '3600'], 'cargo-143 must run the command sleep 3600'
    variables = environment(data)
    for expected in ('CARGO_MODE=bulk', 'GREETING=hello world'):
        assert expected in variables, 'cargo-143 is missing ' + expected + ' from ~/cargo-143/app.env'
    assert 'CARGO_LIMIT=80' in variables, 'CARGO_LIMIT must be 80 in cargo-143'
    inside = podman('exec', 'cargo-143', 'printenv', 'CARGO_LIMIT', success=False)
    assert inside.returncode == 0 and inside.stdout.strip() == '80', 'printenv CARGO_LIMIT inside cargo-143 must print 80'

if wants('beacon-quiet'):
    data = container('beacon-143')
    assert data.get('State', {}).get('Running') is True, 'Container beacon-143 must be running'
    assert data.get('ImageName') == NGINX, 'beacon-143 must run ' + NGINX
    bindings = (data.get('HostConfig', {}).get('PortBindings') or {}).get('80/tcp') or []
    assert any(str(b.get('HostPort')) == '8343' for b in bindings), 'beacon-143 must publish host port 8343 to container port 80'
    config = data.get('Config', {})
    assert as_list(config.get('Entrypoint')) == ['/docker-entrypoint.sh'], 'beacon-143 must keep the entrypoint /docker-entrypoint.sh'
    assert as_list(config.get('Cmd')) == ['nginx', '-g', 'daemon off;'], 'beacon-143 must keep the command of the image'
    quiet = [v for v in environment(data) if v.startswith('NGINX_ENTRYPOINT_QUIET_LOGS=')]
    assert quiet and quiet[0] != 'NGINX_ENTRYPOINT_QUIET_LOGS=', 'beacon-143 must set NGINX_ENTRYPOINT_QUIET_LOGS to a value'
    assert '/docker-entrypoint.sh:' not in log_text('beacon-143'), 'The log of beacon-143 still has lines from /docker-entrypoint.sh'
    page = command(['curl', '-fsS', '--max-time', '5', 'http://127.0.0.1:8343/'], success=False)
    assert page.returncode == 0, 'http://localhost:8343/ does not answer'

if wants('probe-entrypoint'):
    data = container('probe-143')
    assert data.get('ImageName') == BUSYBOX, 'probe-143 must run ' + BUSYBOX
    config = data.get('Config', {})
    assert as_list(config.get('Entrypoint')) == ['/bin/echo'], 'probe-143 must use the entrypoint /bin/echo'
    assert as_list(config.get('Cmd')) == ['probe', 'ready'], 'probe-143 must pass the two arguments probe ready'
    state = data.get('State', {})
    assert state.get('Running') is not True and state.get('Status') == 'exited', 'probe-143 must have run and exited'
    assert state.get('ExitCode') == 0, 'probe-143 must exit with code 0'
    assert 'probe ready' in log_text('probe-143'), 'The log of probe-143 must hold the line probe ready'
