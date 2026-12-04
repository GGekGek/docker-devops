# TD05 Threat model

Scope: the `docker-delivery` Compose stack (proxy, delivery-api, postgres) on my
machine. Image under review: `image=ghcr.io/ggekgek/docker-devops/delivery-api@sha256:b727f306e4fa2f78fa4470d915c81a52667878985d95278566134523b4d1509e`
, confirmed
equal to the running container (`image-match.txt`). Baseline: smoke and
persistence regression passed before this review (`before-smoke.txt`,
`before-regression.txt`, `before-ps.txt`).

Method: for each asset I give an attacker path, a likely abuse, a control, and a
test that could disprove my claim. A control counts as working only if its test
result is in `threat-tests.txt`. Failed or unmeasured items are labelled as such.

## Host observations

- User and groups: `1000`; Docker socket: `srw-rw---- 1 root docker 0 Nov 29 17:09 /var/run/docker.sock` (`threat-tests.txt`)
- Engine: `29.8.1 os=Docker Desktop security=["name=seccomp,profile=builtin"]`; WSL: `yes`
- Published ports: `docker compose port proxy 8080 output`; nothing else published.
- What this means: anyone who can use the Docker engine on this machine controls every container and volume,
  whatever the container hardening is

## 1. Docker daemon

- Attacker path: a process or user that can reach the Docker socket, or a
  container that has it mounted or runs privileged.
- Likely abuse: start a container mounting the host filesystem, read the secret
  volume, or replace the images.
- Control: no container mounts `docker.sock`, none is privileged, none uses host
  networking or adds capabilities; only the proxy publishes a port, on loopback.
- Test that could disprove it: the section 1 checks in `threat-tests.txt`; any
  mount of the socket, `Privileged=true` or added capability makes the claim false.
- Observed: `6/6 PASS`
- Residual risk: the daemon itself is trusted. Anyone who can use it already has
  full control, so container controls do not defend against them.

## 2. Database network

- Attacker path: a compromised proxy or any container joined to the frontend
  network trying to reach `postgres:5432`.
- Likely abuse: password guessing or direct reads of the data.
- Control: PostgreSQL is only on the `backend` network, which is `internal: true`
  and has only the API and PostgreSQL; PostgreSQL publishes no host port; TCP
  logins need the password.
- Test that could disprove it: from a container on the frontend network, connect
  to `postgres:5432` (with a positive control from the backend network), plus a
  password-less `psql` attempt.
- Observed: `5/5 PASS`

## 3. Password file

- Attacker path: anything that can read the `td03-postgres-secret` volume (a
  container mounting it, a process running as group 10001) or the host copy in
  `.secrets/` (backups, Git, evidence, screenshots).
- Likely abuse: log in to PostgreSQL as the application user.
- Control: owner `postgres`, group 10001, mode 0440, mounted read-only in both
  services; the host file is mode 0600 and ignored by Git; the value is never in
  an environment variable, argument or log.
- Test that could disprove it: an arbitrary uid reading the file, and searches for
  the value in `docker inspect`, the Compose model, tracked files, `evidence/`
  and the image history (return codes only, nothing printed).
- Observed: `4/4 PASS, owner:group and mode inside the volue: 70:10001 440`
- Residual risk: the API must read the file, so a compromised API process can
  read the password. That access is inherent to the design.

## 4. API and proxy filesystem

- Attacker path: code execution inside the API or proxy through a request.
- Likely abuse: modify application code or configuration, drop tools, read the
  secret, persist beyond a restart.
- Control: the API runs as uid 10001, the secret mount and the proxy
  configuration are read-only, the secret is group-readable only.
- Test that could disprove it: writes to `/run/secrets` and to the proxy
  configuration must fail, and the API user is not root.
- Observed: `3/3 PASS`. Root filesystem read-only: `10001`. Can the
  API user write to `/app`: `not-writable`.
- Gap observed at baseline: the root filesystem was not read-only and capabilities
  were not dropped; the API user could not write to `/app` (`not-writable`). I added
  `read_only`, `cap_drop: ALL` and `no-new-privileges` later in this lab
  (`hardening-checks.txt`).

## 5. Image identity

- Attacker path: a mutable tag or registry content replaced after my tests.
- Likely abuse: running different code than the code I verified.
- Control: all three images are referenced by digest, the running API container
  uses the exact digest from `release.env`, and its OCI revision label equals the
  build SHA I recorded.
- Test that could disprove it: compare the running container, local image and
  `release.env`; check `docker compose config --images` for `@sha256:` on every
  line.
- Observed: `3 PASS 1 FAIL (OCI revision label differs from the recorded build SHA)`. `/version` reported `git_sha: "unknown"`, so the build revision is not exposed by the API
  and image identity rests on the digest and the OCI label, not on `/version`.

## 6. Runtime dependency: gunicorn

- Attacker path: a tampered or newer package version pulled in at build time.
- Likely abuse: code running inside the API with the API's access.
- Control: dependencies are installed from a hash-locked `requirements.txt` in
  the builder stage.
- Test that could disprove it: the gunicorn version in the running container
  must equal the locked one.
- Observed: `locked=23.0.0 installed=23.0.0`
- Not covered here: known vulnerabilities in this version (that is the scanner's
  job, in the next step) and the other packages.

## Example not assessed: public documentation page

- Page: `https://docs.docker.com/compose/`. Owner: `ewen`. Review date: `2026-11-30T14:42:31Z`.
- Test: the link must still resolve. Observed:
  `checked_at_utc=2026-11-30T14:42:31Z url=https://docs.docker.com/compose/ status=200`.

## Tradeoffs I made

1. Secret in a group-readable volume instead of an environment variable:
   an environment variable would show in `docker inspect`; the file avoids that
   (test in section 3) but the API's group can read it. I accept this because
   the API needs the password anyway.
2. Local socket access inside the postgres container without a password:
   it keeps `docker exec psql` usable for backups and checks. I accept it
   because anyone who can run `docker exec` already controls the daemon
   (section 1), so a password there would not add real protection.
3. Internal backend network: PostgreSQL cannot reach the internet or
   fetch updates; updates happen by replacing the pinned image. I accept that
   for the isolation.

## What this review did not cover

- Vulnerabilities in the image contents: that needs the scanner, and a count
  alone is not a decision.
- Authentication and authorisation of the API itself: the API has no authentication or authorisation of its own (no check in the routes
  `POST /api/items`, `GET /api/items/<id>`); access control rests on the proxy being reachable only on
  127.0.0.1:8080. This is a limit of the course application, not tested further here.
- Denial of service, TLS, and loss of the Docker host.
