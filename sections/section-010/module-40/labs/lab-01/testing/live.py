# Live checks for ats-143-lab-010-04-01. Runs inside testing/check.py.
# Each outcome first needs the learner's container, or a setting the
# learner changes, so the untouched lab fails every outcome.

NGINX = 'docker.io/library/nginx:1.30.8-alpine'
VALKEY = 'docker.io/valkey/valkey:9.2.1-alpine'
MIB = 1024 * 1024


def container(name):
    assert exists('container', name), 'Missing container ' + name
    data = inspect('container', name)
    assert data.get('State', {}).get('Running') is True, 'Container ' + name + ' must be running'
    return data


if wants('beacon-always'):
    data = container('beacon-143')
    assert data.get('ImageName') == NGINX, 'beacon-143 must run ' + NGINX
    bindings = (data.get('HostConfig', {}).get('PortBindings') or {}).get('80/tcp') or []
    assert any(str(b.get('HostPort')) == '8343' for b in bindings), 'beacon-143 must publish host port 8343 to container port 80'
    policy = (data.get('HostConfig', {}).get('RestartPolicy') or {}).get('Name')
    assert policy == 'always', 'beacon-143 must have the restart policy always, not ' + repr(policy)

if wants('restart-on-boot'):
    state = as_user(['systemctl', '--user', 'is-enabled', 'podman-restart.service'], success=False)
    assert state.stdout.strip() == 'enabled', 'podman-restart.service is not enabled in the user session of student'
    assert Path('/var/lib/systemd/linger/' + USER).exists(), 'Lingering must stay on for student'
    assert exists('container', 'beacon-143'), 'Missing container beacon-143'

if wants('cargo-limits'):
    data = container('cargo-143')
    assert data.get('ImageName') == VALKEY, 'cargo-143 must run ' + VALKEY
    host = data.get('HostConfig', {})
    assert host.get('Memory') == 256 * MIB, 'cargo-143 must have a memory limit of 256 MiB'
    assert host.get('NanoCpus') == 500000000, 'cargo-143 must be limited to 0.5 CPUs'

if wants('probe-memory'):
    data = container('probe-143')
    recorded = Path('/var/lib/astrona-lab/probe-143.id')
    assert recorded.exists() and data.get('Id') == recorded.read_text().strip(), 'probe-143 was created again; change the limit of the existing container'
    assert data.get('HostConfig', {}).get('Memory') == 128 * MIB, 'probe-143 must have a memory limit of 128 MiB'
