# TD04 Observations

Every claim points to a file under `evidence/TD04/`. The incident exercise could
not be performed as specified, and this file says so instead of describing a
failure that did not happen.

## Summary

- The Compose stack (proxy, API, PostgreSQL) was defined, started and verified
  healthy from the TD3 images, data and secret volumes.
- I worked alone. No partner introduced a fault, and no genuine proxy failure
  was observed. The incident exercise is therefore **pending**
  (`incident-PENDING.md`). Sections 4 to 9 record what was and was not observed.

## 1. First UTC observation

- No failure was observed. The only timestamp I have is the capture run on the
  healthy stack: `<<value of no-incident-check/incident-start.txt>>`
  (`no-incident-check/incident-start.txt`). It is not an incident time.
- Baseline start of the known-good stack: see `ps-healthy.txt`.

## 2. Known-good definition

- Git revision of `compose.yaml` and `nginx/nginx.conf`: `<<contents of known-good-sha.txt>>`
  (`known-good-sha.txt`).
- Resolved model checked: three services, one host publication
  `127.0.0.1:8080` on the proxy only, and the two preserved external volumes
  `td03-postgres-data` and `td03-postgres-secret` (`model-checks.txt`,
  `resolved-compose.yaml`).
- The TD3 containers and network were removed only after their `course.*`
  labels were checked; the volumes were left in place (`td03-objects-before.txt`,
  `td03-retired.txt`).

## 3. API digest

- Image used by the running API container: `<<DELIVERY_API_IMAGE from release.env>>`.
- It equals the reference in `release.env`; the container image, repo digests and
  the OCI revision label are recorded in `api-image-identity.txt`.
- `GET /version` through the proxy reports `<<git_sha and version from
  baseline-version.json>>` (`baseline-version.json`). <<If it still says
  "unknown", write that the API does not expose the build revision, so image
  identity is proven by the digest and label, not by /version.>>

## 4. Failed request

- **None observed.** The request `GET /healthz` through the proxy returned
  `<<status from no-incident-check/incident-status.txt>>` on the healthy stack
  (`no-incident-check/incident-status.txt`). The saved proxy diff was empty
  (`no-incident-check/proxy-diff.txt`), meaning `nginx/nginx.conf` matched the
  known-good revision.
- Those files are kept as healthy-stack behaviour only. They are not failure
  evidence.

## 5. Internal API and database observations

Taken on the healthy stack, so they show what a normal result looks like, not
the diagnosis of a failure (`no-incident-check/diag-pre-repair.txt`):

- API called inside its own container and by service name, bypassing the proxy:
  `<<results>>`
- PostgreSQL readiness (`pg_isready`): `<<result>>`
- Proxy status and saved proxy log lines: `<<result>>`
- Through the proxy: `/readyz` returned `<<value>>` (`baseline-readyz.json`) and
  the TD3 item (id `<<id>>`) was read through proxy, API and database
  (`baseline-item.json`); the TD3 marker is still in the database
  (`marker-check.txt`).

## 6. Competing hypotheses

No hypothesis was tested against a failure. The checks above separate three
places a 502 could come from, and on the healthy stack every hop was fine:

- proxy-to-API path: not failing (proxy returned `<<status>>`, no error lines);
- API process: not failing (answered directly and by service name);
- database: not failing (`pg_isready` accepting connections, `/readyz` ready).

These are the checks I would compare with a real 502, using
`scripts/td04-diagnose.sh`. This is readiness, not a diagnosis.

## 7. Cause supported by evidence

None. There was no failure, so no cause is supported. I do not name one.

## 8. Smallest repair

None made. No definition was edited and no service was recreated as a repair.
No `repaired-*` files exist, by design.

## 9. Same request after repair

Not applicable. For reference only, the same request on the healthy stack
returned `<<status>>` (see section 4).

## 10. Regression and smoke checks

Run on the healthy stack, so they are baseline results, not post-repair results:

- `scripts/regression.sh`: `<<PASS / FAIL / not run>>`
  (`regression-no-incident.txt`). It compares the TD3 item and marker with the
  TD3 observations, the API digest with `release.env`, and loopback-only
  publication.
- Supplied smoke check: `<<PASS / FAIL / not run>>` (`smoke-no-incident.txt`).
- Final service state: `ps-final.txt`.

## 11. What this exercise did not test

- No fault injected by another person, and no genuine proxy fault, so the whole
  diagnose, decide and repair loop is untested.
- Diagnosis under uncertainty (not knowing which file was changed).
- A repair and the same request returning to normal afterwards.
- Failures of the API or of PostgreSQL themselves, and how readiness reacts.
- Recreating the API container while the proxy keeps running (the proxy
  re-resolves `delivery-api` through Docker DNS, but I did not exercise it).
- The proxy has `<<no health check / a health check>>`, so `--wait` only proves
  `<<that it runs / that /healthz answers through it>>`.
- Load, TLS, and loss of the data volume (the TD3 backup is not retested here).

## 12. Kept for TD5

- Same stack and data: project `docker-delivery`; services `proxy`,
  `delivery-api`, `postgres`; volumes `td03-postgres-data` and
  `td03-postgres-secret` untouched; only the proxy publishes `127.0.0.1:8080`.
- Known-good revision `<<sha>>` and API digest `<<digest>>` are the starting
  point.
- Secret and backup (`.secrets/`, `backups/`) stay ignored by Git and are not
  part of the evidence.
