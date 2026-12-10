# Live checks for ats-143-lab-020-02-01. Runs inside testing/check.py.
# Every outcome first needs its answer file in ~/answers-143, so the untouched
# lab fails. The expected values are read live: the nginx image from the
# learner's store, the probe image from the registry with skopeo as root.

NGINX = 'docker.io/library/nginx:1.30.8-alpine'
PROBE = 'localhost:5000/tools/probe-143:2.1'


def answer(name):
    return user_file('answers-143/' + name).strip()


def nginx_config():
    assert exists('image', NGINX), 'Keep the image ' + NGINX
    return inspect('image', NGINX).get('Config') or {}


def probe_on_registry():
    listed = podman('images', '--format', '{{.Repository}}:{{.Tag}}', success=False)
    assert listed.returncode == 0, 'podman images failed for student'
    assert PROBE not in listed.stdout.split(), PROBE + ' was pulled into the store of student; remove it and read it with skopeo'
    assert root_podman('image', 'exists', PROBE, success=False).returncode != 0, PROBE + ' was pulled into the root store; remove it'
    result = command(['sudo', '-n', 'skopeo', 'inspect', '--tls-verify=false', 'docker://' + PROBE], success=False, timeout=60)
    assert result.returncode == 0, 'The lab registry does not answer for ' + PROBE
    return json.loads(result.stdout)


if wants('nginx-port'):
    given = answer('nginx-port.txt')
    ports = list((nginx_config().get('ExposedPorts') or {}).keys())
    assert len(ports) == 1, 'Expected one exposed port on ' + NGINX
    accepted = {ports[0], ports[0].split('/')[0]}
    assert given in accepted, 'nginx-port.txt does not hold the port that ' + NGINX + ' exposes'

if wants('stop-signal'):
    given = answer('stop-signal.txt')
    expected = nginx_config().get('StopSignal') or ''
    assert expected, NGINX + ' has no stop signal'
    assert given == expected, 'stop-signal.txt does not hold the stop signal of ' + NGINX

if wants('probe-owner'):
    given = answer('probe-owner.txt')
    expected = (probe_on_registry().get('Labels') or {}).get('io.astrona.owner', '')
    assert expected, PROBE + ' has no io.astrona.owner label'
    assert given == expected, 'probe-owner.txt does not hold the io.astrona.owner label of ' + PROBE

if wants('probe-digest'):
    given = answer('probe-digest.txt')
    expected = probe_on_registry().get('Digest', '')
    assert expected.startswith('sha256:'), PROBE + ' has no digest on the registry'
    assert given in (expected, expected[len('sha256:'):]), 'probe-digest.txt does not hold the digest of ' + PROBE + ' on the registry'
