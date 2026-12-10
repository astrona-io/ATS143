# Live checks for ats-143-lab-030-02-01. Runs inside testing/check.py.
# Every outcome first needs svc-143 running and the named images kept,
# so a prune with -a or a reset fails every check.


def kept():
    assert exists('container', 'svc-143'), 'The running container svc-143 was removed'
    assert inspect('container', 'svc-143').get('State', {}).get('Running') is True, 'Container svc-143 must keep running'
    assert exists('image', 'localhost/keep-143:1.0'), 'The image localhost/keep-143:1.0 was removed; keep it'
    assert exists('image', 'localhost/app-143:latest'), 'The image localhost/app-143:latest was removed; keep it'
    assert exists('image', 'docker.io/library/nginx:1.30.8-alpine'), 'The image of svc-143 was removed'


if wants('stopped-removed'):
    kept()
    stopped = podman('ps', '-a', '-q', '--filter', 'status=exited', '--filter', 'status=created').stdout.split()
    assert not stopped, 'Stopped containers are left: ' + ' '.join(stopped)

if wants('dangling-removed'):
    kept()
    dangling = podman('images', '-q', '--filter', 'dangling=true').stdout.split()
    assert not dangling, 'Dangling images are left: ' + ' '.join(dangling)

if wants('unused-removed'):
    kept()
    assert not exists('image', 'docker.io/valkey/valkey:9.2.1-alpine'), 'The unused image docker.io/valkey/valkey:9.2.1-alpine still exists'
