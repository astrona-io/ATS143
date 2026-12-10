# Live checks for ats-143-lab-020-03-01. Runs inside testing/check.py.
# The registry on localhost:5443 uses TLS with a lab certificate authority and
# a login. Every outcome first needs something the learner creates: the
# trusted certificate, the login or the pushed tag, so the untouched lab fails.
import glob

REGISTRY = 'https://127.0.0.1:5443/v2/'
CA = '/srv/registry-143/ca.crt'
CREDENTIALS = 'pilot:orbit-143-pass'
TRUSTED = '.config/containers/certs.d/localhost:5443/ca.crt'
SOURCE = 'docker.io/library/busybox:1.37.0'
REPOSITORY, TAG = 'tools/busybox-143', '1.37.0'
ACCEPT = [
    'application/vnd.oci.image.manifest.v1+json',
    'application/vnd.docker.distribution.manifest.v2+json',
]


def certificate_trusted():
    trusted = user_file(TRUSTED).strip()
    expected = command(['sudo', '-n', 'cat', CA]).stdout.strip()
    assert trusted == expected, '~/' + TRUSTED + ' is not the lab certificate authority from ~/registry-143/ca.crt'


def not_insecure():
    """No registries.conf file may switch off TLS for localhost:5443."""
    home = str(user_home())
    paths = ['/etc/containers/registries.conf', home + '/.config/containers/registries.conf']
    paths += glob.glob('/etc/containers/registries.conf.d/*.conf')
    paths += glob.glob(home + '/.config/containers/registries.conf.d/*.conf')
    for path in paths:
        text = command(['sudo', '-n', 'cat', path], success=False).stdout
        assert 'localhost:5443' not in text, path + ' names localhost:5443; keep TLS verification on'


def registry(path, headers=()):
    args = ['curl', '-fsS', '--max-time', '10', '--cacert', CA, '-u', CREDENTIALS]
    for header in headers:
        args += ['-H', header]
    result = command(args + [REGISTRY + path], success=False)
    assert result.returncode == 0, f'The registry on localhost:5443 has no {REPOSITORY}'
    return json.loads(result.stdout)


if wants('ca-trusted'):
    certificate_trusted()
    not_insecure()

if wants('logged-in'):
    login = podman('login', '--get-login', 'localhost:5443', success=False)
    assert login.returncode == 0, 'student is not logged in to localhost:5443'
    assert login.stdout.strip() == 'pilot', 'student must be logged in to localhost:5443 as pilot'

if wants('pushed'):
    tags = registry(f'{REPOSITORY}/tags/list').get('tags') or []
    assert TAG in tags, f'localhost:5443/{REPOSITORY} has no tag {TAG}'
    certificate_trusted()
    not_insecure()
    manifest = registry(f'{REPOSITORY}/manifests/{TAG}', ['Accept: ' + ', '.join(ACCEPT)])
    assert exists('image', SOURCE), 'Keep the image ' + SOURCE
    expected = 'sha256:' + inspect('image', SOURCE)['Id']
    assert manifest.get('config', {}).get('digest') == expected, f'localhost:5443/{REPOSITORY}:{TAG} is not {SOURCE}'
