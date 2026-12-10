# Live checks for ats-143-lab-020-04-01. Runs inside testing/check.py.
# A docker-archive keeps each image's config digest (the image ID) and names
# in manifest.json, so the checks compare those with the images in the store.
# The manifest list must name the two per-platform busybox images that setup
# copied into the registry, and --all must have copied both into multi-143.

BACKUP = '/home/student/backup-143/images.tar'
INCOMING = '/home/student/incoming-143/tool-143.tar'
SOURCES = ['docker.io/library/busybox:1.37.0', 'quay.io/podman/hello:latest']
TOOL = 'localhost/tool-143:2.0'
REGISTRY = 'http://127.0.0.1:5000/v2/'
LIST_ACCEPT = [
    'application/vnd.oci.image.index.v1+json',
    'application/vnd.docker.distribution.manifest.list.v2+json',
]
IMAGE_ACCEPT = [
    'application/vnd.oci.image.manifest.v1+json',
    'application/vnd.docker.distribution.manifest.v2+json',
]
PLATFORMS = {
    'amd64': 'sha256:66a6306db78bf2dbf3487f293aa8d6990d8e506fdffab9cc43fe422becf886e4',
    'arm64': 'sha256:d82c2ab94640ded77cf76514ce6a84870761105058a4a9e51b05a8a79be97a6c',
}


def archive_entries(path):
    result = command(['sudo', '-n', 'tar', '-xOf', path, 'manifest.json'], success=False)
    assert result.returncode == 0, f'{path.replace("/home/student", "~")} is missing or is not a docker-archive'
    entries = json.loads(result.stdout)
    assert isinstance(entries, list), f'{path.replace("/home/student", "~")} has no image list'
    return entries


def image_id(name):
    assert exists('image', name), 'Missing image ' + name
    return inspect('image', name)['Id']


def config_id(entry):
    return str(entry.get('Config', '')).split('/')[-1].removesuffix('.json')


def registry(path, accept):
    args = ['curl', '-fsS', '--max-time', '10', '-H', 'Accept: ' + ', '.join(accept)]
    result = command(args + [REGISTRY + path], success=False)
    assert result.returncode == 0, 'The registry on localhost:5000 has no ' + path
    return json.loads(result.stdout)


if wants('archive-saved'):
    entries = archive_entries(BACKUP)
    for source in SOURCES:
        matching = [entry for entry in entries if source in (entry.get('RepoTags') or [])]
        assert matching, f'~/backup-143/images.tar has no image named {source}'
        assert config_id(matching[0]) == image_id(source), f'~/backup-143/images.tar holds another image as {source}'

if wants('image-loaded'):
    assert exists('image', TOOL), 'Missing image ' + TOOL
    incoming = archive_entries(INCOMING)
    assert config_id(incoming[0]) == image_id(TOOL), TOOL + ' is not the image from ~/incoming-143/tool-143.tar'

if wants('manifest-pushed'):
    index = registry('multi-143/manifests/1.0', LIST_ACCEPT)
    assert index.get('mediaType') in LIST_ACCEPT, 'localhost:5000/multi-143:1.0 is not a manifest list'
    found = {}
    for entry in index.get('manifests') or []:
        platform = entry.get('platform') or {}
        assert platform.get('os') == 'linux', 'localhost:5000/multi-143:1.0 has an entry that is not for linux'
        found.setdefault(platform.get('architecture'), []).append(entry.get('digest'))
    assert sorted(found) == sorted(PLATFORMS), 'localhost:5000/multi-143:1.0 must list exactly linux/amd64 and linux/arm64'
    for architecture, digest in PLATFORMS.items():
        assert found[architecture] == [digest], f'The {architecture} entry of localhost:5000/multi-143:1.0 is not base/busybox-143:{architecture}'
        registry('multi-143/manifests/' + digest, IMAGE_ACCEPT)
