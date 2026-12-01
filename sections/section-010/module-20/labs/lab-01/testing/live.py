# Live checks for ats-143-lab-010-02-01. Runs inside testing/check.py.
# The registry on localhost:5000 must hold each source image under its new
# name; the config digest of the pushed manifest is the source image ID.

REGISTRY = 'http://127.0.0.1:5000/v2/'
ACCEPT = [
    'application/vnd.oci.image.manifest.v1+json',
    'application/vnd.docker.distribution.manifest.v2+json',
]
HELLO = ('quay.io/podman/hello:latest', 'apps/hello-143', '1.0')
BUSYBOX = ('docker.io/library/busybox:1.37.0', 'tools/busybox-143', '1.37.0')


def registry(path, headers=()):
    args = ['curl', '-fsS', '--max-time', '10']
    for header in headers:
        args += ['-H', header]
    result = command(args + [REGISTRY + path], success=False)
    assert result.returncode == 0, 'The registry on localhost:5000 has no ' + path.split('/manifests/')[0].split('/tags/')[0]
    return json.loads(result.stdout)


def pushed(source, repository, tag):
    tags = registry(f'{repository}/tags/list').get('tags') or []
    assert tag in tags, f'localhost:5000/{repository} has no tag {tag}'
    manifest = registry(f'{repository}/manifests/{tag}', ['Accept: ' + ', '.join(ACCEPT)])
    assert exists('image', source), 'Keep the image ' + source
    expected = 'sha256:' + inspect('image', source)['Id']
    assert manifest.get('config', {}).get('digest') == expected, f'localhost:5000/{repository}:{tag} is not {source}'


if wants('pushed-hello'):
    pushed(*HELLO)

if wants('pushed-busybox'):
    pushed(*BUSYBOX)

if wants('local-tags-removed'):
    pushed(*HELLO)
    pushed(*BUSYBOX)
    for _, repository, tag in (HELLO, BUSYBOX):
        assert not exists('image', f'localhost:5000/{repository}:{tag}'), f'Remove the name localhost:5000/{repository}:{tag} from your store'
