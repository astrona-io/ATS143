#!/usr/bin/env bash
# Lab: Fedora 45 with the pinned Podman, a systemd user session for student,
# busybox in the rootless store, and a private registry on localhost:5443 with
# TLS and a login. student gets the certificate authority file and the
# password in ~/registry-143, but trusts nothing and is logged in nowhere.
set -euo pipefail
lab="ats-143-lab-020-03-01"
if [[ "$(cat /etc/astrona-lab 2>/dev/null)" != "$lab" ]]; then
  printf 'Refusing to run outside the lab VM of %s\n' "$lab" >&2
  exit 1
fi
source "$(dirname "$0")/helpers.sh"

# The private registry: registry 3 as a root container on localhost:5443,
# with TLS (a server certificate signed by a lab certificate authority) and
# htpasswd authentication for the user pilot. The certificates and the bcrypt
# password entry were made once with openssl and bcrypt and are stored here, so
# the VM needs neither tool. The learner does not see the container in
# `podman ps`, and no registries.conf entry marks it insecure.
REGISTRY_FILES=/srv/registry-143
write_registry_file() {
  sudo tee "$REGISTRY_FILES/$1" >/dev/null
}
start_private_registry() {
  local attempt code
  sudo mkdir -p "$REGISTRY_FILES"
  write_registry_file ca.crt <<'PEM'
-----BEGIN CERTIFICATE-----
MIIDDDCCAfSgAwIBAgIUEJY4lnR2G0swGFZjE5qc+Y2BtvQwDQYJKoZIhvcNAQEL
BQAwHTEbMBkGA1UEAwwSQXN0cm9uYSBMYWIgQ0EgMTQzMCAXDTI2MTIxMDA3MjI1
N1oYDzIwNTExMjA0MDcyMjU3WjAdMRswGQYDVQQDDBJBc3Ryb25hIExhYiBDQSAx
NDMwggEiMA0GCSqGSIb3DQEBAQUAA4IBDwAwggEKAoIBAQDqz6MsufYaxt0UD1UZ
Sm+NbT9VbJjg3Tzqa7/zwO393zv0m+UHuUkqYzCYPk2GNuomdBztpXXJpo2iw4AH
nb7mEghQVvv5s0Dqx6zEStvMWN5sfhzssumjn4D1vFm96w+Lz64s9ggD06U3BAZN
RK34dBDI3LLGYk8BWQyPh9QelVIsAK8XqLY/MvJFV4qQ87f/9YNmraa6Vf0lYQ1b
YBw60awNhSt9+gvLJBedFSr+qnuHT2rYMq9pcxEPJMXqcAfRP7SPTOM7/VmxemA3
RMNEUe3goihLaPFg0vAe4wK2csZIWWeFk6btxyuv/P6lebIXSbd5LiDfmieY4PU4
hsVLAgMBAAGjQjBAMB0GA1UdDgQWBBRS7wvFmCFrU57joFE8YHU8Av2H7jAPBgNV
HRMBAf8EBTADAQH/MA4GA1UdDwEB/wQEAwIBBjANBgkqhkiG9w0BAQsFAAOCAQEA
NExHHFpUg2EPIGOa4vFVyx318Xy+/wFpJrldUBzWn97RW4wMkGrFYQbPcLseKVXE
gR3IYnuJJjbKTRFhCTBHV2Ov2q3B3dcyah8unYenv+G7OzwBs6p2UUjsiFKsf1SK
y8x5WCFSV5khP+Vhprc/feIoehmdXSbPcBw6GgS+8vIrPo90x5EK1Zvnx/0Wj3cd
Eh0/HgyyjsAjo1OJ7v7cSfRZq9pqEGL2JgyQtyz8r7HP1MGV41gucmEXOuUEy9dp
lRRrOn8lyamxpWGVx+XqRD2t4aAkUJX9QWE7eHmCtmqP1Sg3SH5JetrJdvKM1tio
wTUdkdsgHRY0SjPsR4EHWA==
-----END CERTIFICATE-----
PEM
  write_registry_file registry.crt <<'PEM'
-----BEGIN CERTIFICATE-----
MIIDDzCCAfegAwIBAgIUbTOfpSZhrL8v/1iabaBp8jGXk1wwDQYJKoZIhvcNAQEL
BQAwHTEbMBkGA1UEAwwSQXN0cm9uYSBMYWIgQ0EgMTQzMCAXDTI2MTIxMDA3MjI1
N1oYDzIwNTEwODAxMDcyMjU3WjAUMRIwEAYDVQQDDAlsb2NhbGhvc3QwggEiMA0G
CSqGSIb3DQEBAQUAA4IBDwAwggEKAoIBAQDi+Nw4uK7kzNxt02nHNGcbP3CGcdva
mNsnLtGG3Hl/ZpWTXsFOeOWnvCL1yoL24YuQxnZZCRojKsobGAy6mKpfOl6E1/b6
xG41HhqtEY4xal59mYBp17B0+EREfCx/ykMqdbteVIC5sO4eWyogixqLPMkO0xIR
nj8esP4SiISzwqOHKPjOiGjmI6l7dVkjliRfLvmw2Y1n4girarbjs0Fxjea10o4w
8P1vJz7vVYbhPUTNbTsQDnHg/C7HIH1nAuW/sglrkT28baBqqkCz1PywQPlW3Kva
CPf7XoiAby1S8MlgysoodwexuC9CzxStCu583iJRFffBmL3ioachIflVAgMBAAGj
TjBMMBoGA1UdEQQTMBGCCWxvY2FsaG9zdIcEfwAAATAJBgNVHRMEAjAAMA4GA1Ud
DwEB/wQEAwIFoDATBgNVHSUEDDAKBggrBgEFBQcDATANBgkqhkiG9w0BAQsFAAOC
AQEAPMX0r7YLy6kt2pnbiqIklcwxbhc4dg107Z0AlazOWZM6Br91YZFDMKiIZ8o1
ja9yIkRFcP2HVajCDTRgSfuv0NIRPCLDjx5vM+a0njKGdAOvvkOF3AATh1ahI0Oc
PtzUufPYx1iTwjNqC3eKY5kzKkuIl7ktdWp4fDTHa652D8WQnRQGOHFI+sfyrXW/
WqSbSr2JPY+SHGzkKfjbTtWRozwY16pa/gb/ARCkZM8YUIKpCQ9eQIhqH+pYsRAh
Ev9dPZxiboczMXhhinKUzDL4S+/2AvuheGLp2B/j3wXrJMyZL/9uJ+iLe8l9QJcj
/m9/eKi3elhMbxYfrbUq7XCN6A==
-----END CERTIFICATE-----
PEM
  write_registry_file registry.key <<'PEM'
-----BEGIN PRIVATE KEY-----
MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQDi+Nw4uK7kzNxt
02nHNGcbP3CGcdvamNsnLtGG3Hl/ZpWTXsFOeOWnvCL1yoL24YuQxnZZCRojKsob
GAy6mKpfOl6E1/b6xG41HhqtEY4xal59mYBp17B0+EREfCx/ykMqdbteVIC5sO4e
WyogixqLPMkO0xIRnj8esP4SiISzwqOHKPjOiGjmI6l7dVkjliRfLvmw2Y1n4gir
arbjs0Fxjea10o4w8P1vJz7vVYbhPUTNbTsQDnHg/C7HIH1nAuW/sglrkT28baBq
qkCz1PywQPlW3KvaCPf7XoiAby1S8MlgysoodwexuC9CzxStCu583iJRFffBmL3i
oachIflVAgMBAAECggEANDz5lnZvDkrWGtLTIB1/84X81HylEKEoo1KDt8nLjtZh
65qd2/04Qgwrca2Lyd1sPURoHaLaKKji/ixhVZrob2VkNqfr+Jg4EzKcCiQluVrV
Z4vqQbH6M1mmgKqhpUG8hqu1FYdWXyaJD2SFBBtv3wb88VQD7xkgRuSOfV59SE+/
Ur4/GnisgAnIudOgaiVk+i4bAwu7qv7rW0BdNqzvORMFYo823xQJGRxiJzPONGmg
V0fN47fxXP+2ctcCFHUKLmEyKGv98Mj9Ovlkrjojuh06EMSzC3lerxg8+i9bWYN6
Zq49GChwFLirRYPFkcUoi/vLuHp38OGMBgi/o6qkUQKBgQD0KA4ssrtnMDGLu4PR
eEeORo+CtdMHTF/sI6v91VVDQj5eRqwFs53KXqTakxonBi0z66d37c9WXdFFwFmF
/4DGari42Mk38c0oSC4lJOdNtQe5i/KcDvcHpVWg6WFUzcHfAkpQ1ev8M/uVJwPu
mLPQIC70SLN39K+BtXtC3euirQKBgQDt+2irFePIqeHYCN3yzS2fzZILhMJVn10b
KT14xfYXRQFm9IZXo30RHhzk1G3+3Uwm1BuAus3KkIPUFPd5a50QOmFr57L6vOfw
W5pDvOi+0hEdiveTISvi+JiBTvewIO504o009dCm+qotxaABB0jqfh0a7zQMNsIh
/KW2zLuuSQKBgDjkSIFD2IUv5qufsxSRSWMur+wOQDEYK9XTbhVEq4xzmCLRpu3h
L6hjK1i/JD3po4jQpYI9iK2gSM5PBs1Bfxk87vQrl5+QmXSEdTQ0iC1EPJuQr6SL
nCZM8UoAd6ySEVXMq9JwNn/bAQl9QN5M+MFLboV/l0ohWvAHgMRQ/8I1AoGAecrk
skotnRB0KJ/BFvWyl8oZKBP1cORyPehJMXn+i8IhCZOy/T8KTqxelS2ybXDL/EMp
ICR6FWUIUo24aUeNxjRaj2Kw0mnDOdtng6s2YhIX+EqakY20bCBVzDehw13XK7KW
GbiD5DD8zxgI3v3fb0LDmnk45ddQWxx1oqv8kSECgYEAzf6pFXC8jaRZE856q8Q7
naIvziVsEjqWc47pc2Zqpj62bbCncToA8LmFKtdNCoE66anhSnCoawI6mhV4QpOQ
2HYYIo1RIHdRZ7ITdfSU0Gbx3kBq/s4TJAW6are7fl6PlR/paGsiDHapcmKWY3DN
yEByFsJhOxn2kcdYCS2mg3g=
-----END PRIVATE KEY-----
PEM
  write_registry_file htpasswd <<'HTPASSWD'
pilot:$2b$10$mctj7eZYUvFjMn2zafUXqeianvr75v9ZTSGZvzeHibitaa4aJ/BuS
HTPASSWD
  sudo chmod 0600 "$REGISTRY_FILES/registry.key"
  copy_image root "$IMAGE_REGISTRY"
  sudo podman run -d --replace --name registry-143 -p 5443:5000 \
    -v "$REGISTRY_FILES:/certs:ro,Z" \
    -e REGISTRY_HTTP_TLS_CERTIFICATE=/certs/registry.crt \
    -e REGISTRY_HTTP_TLS_KEY=/certs/registry.key \
    -e REGISTRY_AUTH=htpasswd \
    -e REGISTRY_AUTH_HTPASSWD_REALM=registry-143 \
    -e REGISTRY_AUTH_HTPASSWD_PATH=/certs/htpasswd \
    "${IMAGE_REGISTRY%@*}" >/dev/null
  # Ready when the registry answers 401 (login required) over verified TLS.
  for attempt in $(seq 1 30); do
    code="$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 --cacert "$REGISTRY_FILES/ca.crt" https://localhost:5443/v2/ || true)"
    if [[ "$code" == 401 ]]; then
      return 0
    fi
    sleep 2
  done
  printf 'The private registry on localhost:5443 did not answer\n' >&2
  return 1
}

install_podman
enable_linger
preload_image "$IMAGE_BUSYBOX"
start_private_registry
sudo cat "$REGISTRY_FILES/ca.crt" | write_student_file registry-143/ca.crt
printf 'orbit-143-pass\n' | write_student_file registry-143/password.txt
as_student chmod 0600 /home/student/registry-143/password.txt
# Start state: no trusted certificate, no login, no pushed image.
as_student rm -rf /home/student/.config/containers/certs.d/localhost:5443
as_student podman logout --all >/dev/null 2>&1 || true
as_student podman rmi --ignore localhost:5443/tools/busybox-143:1.37.0 >/dev/null
