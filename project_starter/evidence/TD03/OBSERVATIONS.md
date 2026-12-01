# TD03 Observations

Each claim below points to a file under `evidence/TD03/`. Values in this file
come from the runs described here, not from memory.

## Environment

- API image (registry digest, from `release.env`): `ghcr.io/ggekgek/docker-devops/delivery-api@sha256:b727f306e4fa2f78fa4470d915c81a52667878985d95278566134523b4d1509e` (the TD02 push, `evidence/TD02/pull-digest.txt`; the TD03 files do not repeat the coordinate)
- Source commit of that image: `a197aee7b4dbc0f1a06514d638f91f15117ab881`
- Services: `postgres` (container `td03-postgres`) and `delivery-api`
  (container `td03-delivery-api`), on the private bridge `td03-private`.
- Every object I created carries `course.lab=TD03` and
  `course.environment=course-lab` (`objects.txt`).

## 1. Private reachability

- **Network membership**: both services are attached to `td03-private` only.
  Nothing else was added to the network (`objects.txt`, `limits-mounts.txt`).
- **Service-name DNS**: a temporary peer container on the same network reached
  PostgreSQL as `postgres:5432` (`postgres:5432 - accepting connections`) and
  the API as `http://delivery-api:8000` (`peer-checks.txt`).
- **Readiness**: from the peer, `/readyz` returned HTTP 200 with
  `{"dependency":"postgres","status":"ready"}`. Before PostgreSQL existed
  (TD02) the same endpoint could not report ready (`evidence/TD02/`).
- **No host bindings**: `docker inspect` shows `HostConfig.PortBindings={}` for
  both containers. `NetworkSettings.Ports` lists `5432/tcp` and `8000/tcp` as
  `null`, which means exposed by the image but not published (`ports.txt`).
  `docker port` printed nothing for either container.
- **Hardening applied**: PostgreSQL limited to 512 MiB, 1 CPU, 200 processes;
  API limited to 256 MiB, 0.5 CPU, 100 processes; swap equal to memory.
  The API runs as `10001:10001`. The password volume is mounted read-only
  (`rw=false`) in both services (`limits-mounts.txt`).

## 2. Persistence

- I inserted a row with SQL and created an item with `POST /api/items`, both
  carrying the synthetic marker `td03-persist-20261130110528`:
  - SQL row: id `2`, created_at `2026-11-30 10:05:29.281169+00`
  - API item: id `3`, created_at `2026-11-30 10:05:30.135566+00` (`persist/before-row.txt`,
    `persist/before-item.txt`)
- I stopped and removed only the two labelled service containers. The volumes
  `td03-postgres-data` and `td03-postgres-secret` stayed in place
  (`persist/after-remove.txt`).
- I re-ran `scripts/td03-run.sh`, waited for readiness, and read both records
  back. They were identical to the first read, timestamps included
  (`persist/compare.txt`).
- Container IDs changed: `td03-postgres` `227cbc7068ea` -> `1c331a5aa4cb`,
  `td03-delivery-api` `a50b28a86ec1` -> `12e743ea2d5c`
  (`persist/before-container-ids.txt`, `persist/after-container-ids.txt`).
- The second start logged `Skipping initialization`, so the init SQL did not
  run again (`persist/second-start-init.txt`).
- **Why this supports persistence**: `docker rm` destroys a container's
  writable layer, and a new container ID means a new layer. A record that
  survives under a new ID therefore cannot have been stored in the old
  container; it was read from the named volume mounted on the PostgreSQL data
  directory. A plain `docker restart` keeps the same container and layer, so
  surviving data would not separate those two explanations. The marker was
  inserted at runtime, so it cannot come from the init script either.
- Note: the first-start log in `persist/first-start-init.txt` shows the same
  message as the second start, because the data volume already held a database
  before this test. It does not prove the first initialisation, and I do not
  rely on it.

## 3. Recovery

- **Backup**: `pg_dump -Fc` of the working database into `backups/td03.dump`
  (2757 bytes, `backup/dump-size.txt`). `pg_restore --list` shows the
  `items` table definition and data (`backup/restore-list.txt`).
- **Checksum**: SHA-256 `f75f54465d0255d7f265da5a7c955326d94f4f2f56ce077e33cf9d259facd859` (`backup/td03.dump.sha256`), recorded right
  after the dump and checked with `sha256sum -c` before restoring.
- **Restore target**: a separate container `td03-restore` with a new
  disposable volume `td03-restore-data`, `--network none` and no published
  port (`backup/restore-isolation.txt`: `network=none ports={}`). It used
  `POSTGRES_HOST_AUTH_METHOD=trust` because it is unreachable from anything
  else and holds only synthetic data, so my real password was never used there.
- **Elapsed restore time**: `pg_restore` took 219 ms
  (`backup/restore-timing.txt`), measured around the `docker exec` call on an
  already started, empty target. The dataset is a few rows, so this figure is
  a lower bound, not a forecast.
- **Matching records**: the `items` table in the restored database is
  identical to the working one (`backup/original-items.txt` vs
  `backup/restored-items.txt`, values and timestamps), the row-count and md5
  fingerprints match, and the item created through the API (id `3`) has the
  same id and name as the restored row (`backup/api-item-compare.txt`). The
  marker `td03-persist-20261130110528` is present in the restored database.
- **Working database unaffected**: same container ID, start time and restart
  count before and after, same fingerprint, `pg_isready` and `/readyz` still OK
  (`backup/working-before.txt`, `backup/working-after.txt`,
  `backup/working-ready.txt`).
- **Cleanup**: only `td03-restore` and `td03-restore-data` were removed, after
  every check passed and after their labels were verified. `td03-postgres-data`
  and `td03-postgres-secret` remain (`backup/cleanup-state.txt`).

## 4. Limits of this evidence

- The dump proves recovery of the records captured when `pg_dump` ran. Anything
  written afterwards is not in the archive, so the recovery point is the time of
  the last dump. I did not define or measure a recovery point objective.
- The measured restore time covers a tiny dataset on one idle machine. It does
  not include detecting a failure, provisioning a target or reconnecting the
  API, so it is not a recovery time objective.
- This is not a complete disaster-recovery setup: the dump and the volumes sit
  on the same host and Docker engine, there is no off-site or encrypted copy,
  and nothing is scheduled.
- `pg_dump` of one database does not include roles or the password. The secret
  lives in a separate volume that this procedure does not back up, so a restore
  on another machine would also need that secret.
- The checksum detects accidental corruption of the file, not deliberate
  tampering.
- I restored into a disposable instance with trust authentication and compared
  data with SQL and the API's read of the original; I did not point an API at
  the restored database.

## 5. Secret and artifact handling

- The password was generated into `.secrets/postgres_password` (mode 0600,
  ignored by Git) and copied into the Docker volume without being displayed. It
  never appeared in a command argument, environment variable, log or evidence
  file.
- `backups/td03.dump` is ignored by Git and is not under `evidence/`; only its
  checksum is shared.
- Before committing I checked that neither the secret value nor the dump is
  tracked or present in the evidence (commands in the commit step).

## 6. Handover to TD4 (Compose behind a proxy)

- Service names to keep: `postgres` and `delivery-api`; network `td03-private`;
  volumes `td03-postgres-data` (PostgreSQL data directory) and
  `td03-postgres-secret` (read-only in both services at `/run/secrets`, file
  `postgres_password`, owned by the `postgres` UID with group 10001, mode 0440).
- Both services publish no port today; the proxy should be the only published
  entry point and reach the API as `delivery-api:8000`.
- The API reads `POSTGRES_PASSWORD_FILE`; the other connection settings are the
  `API_ENV` entries of `scripts/td03-run.sh`.
- Health endpoints: `/healthz` (liveness) and `/readyz` (needs PostgreSQL).

## Known gap

- `GET /version` reported `git_sha: "unknown"` and `version: "0.0.0-dev"` in
  `peer-checks.txt`. The image label `org.opencontainers.image.revision` holds
  the real commit, but the API did not expose it at TD03 time. This was fixed
  later, in TD06 (the Dockerfile now sets `APP_VERSION` and `GIT_SHA`, image p2);
  the TD03 evidence above is left as observed.
