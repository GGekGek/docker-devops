# TD05 Observations

All values come from files under `evidence/TD05/` (mainly `observation-facts.txt`).
A step that was not run is marked BLOCKED with the reason.

## Environment
- UTC time of this write-up: 2026-11-30T15:44:16Z (`observation-facts.txt`)
- Docker client/server: 29.8.1 / 29.8.1; Compose: 5.5.1; rootless engine: no

## Image identity
- Digest under review (`image-under-review.txt`): `ghcr.io/ggekgek/docker-devops/delivery-api@sha256:b727f306e4fa2f78fa4470d915c81a52667878985d95278566134523b4d1509e`
- Digest in `release.env` and in the running API container: equal (`image-match.txt`: MATCH, image id `sha256:e9af0196f32c...`)
- OCI revision label vs recorded build SHA: the label is `213a2ea12d8c...`, the recorded SHA is `a197aee7b4db...`. The recorded SHA is an
  ancestor of the label, so the image was built later than the record. The original check (label equals
  recorded SHA) keeps failing and is kept as evidence; the TD02 record was not edited

## Scan
- Scanner image and database status (`scan-run.txt`, `trivy-version.txt`,
  stderr files): Trivy 0.73.0 pinned by digest; the vulnerability database was downloaded during this run
  (`[vulndb] Need to update DB`, successful download at 2026-11-30T14:51:20Z), so it was current at scan time
- SBOM and scan hashes: `scanner-artifacts.sha256`; `sha256sum -c` result:
  OK for both files
- Findings by severity (unfiltered, `scan-summary.txt`): 318 findings: HIGH 61, MEDIUM 147, LOW 92, UNKNOWN 18, no CRITICAL; 92 have a fix available
  (Debian 13.7 packages and one Python target). The count alone is not a decision

## Triage (`TRIAGE.md`)
- Decision (draft of 2026-12-05, owner Ewen to confirm): 29 groups. The 8 with a fixed version -> rebuild (done
  in TD06, owner Ewen, review 2026-12-05). The 21 with no fixed version -> time-bounded accept until Debian
  publishes a fix, review 2026-12-19.
- Reachability evidence: `../TD06/reachability.txt` covers only the 8 fixed packages (4 loaded by a running
  process, 4 not). For the 21 unfixed groups reachability is `unknown`: no TD05 file measures it.
- Limit: only the API image was scanned; proxy and PostgreSQL images: BLOCKED,
  not part of this step.

## Controls
- API and proxy: non-root, read-only root, `ALL` capabilities dropped, no new
  privileges (`runtime-controls.txt`, `api-identity.txt`, `proxy-identity.txt`,
  `hardening-checks.txt`): all checks PASS (`hardening-checks.txt`, 0 failed): proxy 101:101 and API 10001:10001,
  `CapEff` 0, `NoNewPrivs` 1, read-only root, tmpfs `/tmp`, limits 128 MiB/256 MiB RAM, 0.5 CPU, 64/100 PIDs
- PostgreSQL runs as the postgres uid with a writable data volume and a writable
  root (documented exception): `postgres-identity.txt`.
- Only the proxy is published, on loopback (`hardened-ps.txt`, `ports.txt`).

## Allowed and denied
- Allowed: `allowed-after-denial.txt` (smoke): PASS
- Denied: root write to `/app` refused with `touch: cannot touch '/app/td05-denied': Read-only file system`, exit code 1
  (`root-write-denied.txt`); proxy root write to `/etc/nginx`: `Read-only file system`, exit 1
  (`proxy-root-write-denied.txt`); write to the secret mount: `Permission denied`, exit 1
  (`secret-mount-write-denied.txt`). `denial-summary.txt` flags that last one as FAIL/inconclusive because
  the refusal is a permission error, not the read-only error the check expected; I report it as observed
- Secret value not found in local evidence: `secret-evidence-scan.txt`: PASS, the current password value was not found

## Recovery (definition replay, not an image rollback)
- Known-good definition: `70941fcfe03f68354fb3af863572618086737ac1` (`replay-run.txt`); hardened definition:
  `599aaddb5d7af1ceb2c5e4c6b045e0b90d2e8e21` (`hardened-sha.txt`)
- Differences explained: the diff only adds controls: for proxy and API `user`, `read_only: true`, a `/tmp` tmpfs, `cap_drop: ALL`
  and `no-new-privileges`; for PostgreSQL `user: 70:70`, `cap_drop: ALL` and `no-new-privileges`, with
  its writable root and data volume kept as a documented exception
- Known-good smoke: PASS (`known-good-smoke.txt`); controls absent as
  expected (`known-good-controls.txt`).
- Return to hardened: smoke PASS, regression PASS (`ALL REGRESSION CHECKS PASSED`)
  (`returned-hardened-smoke.txt`, `returned-hardened-regression.txt`).
- Named data and secret volumes unchanged (`replay-volumes-*.txt`).

## Steps not run
- Cloud host firewall and SSH tunnel check: BLOCKED: this lab ran locally on Docker Desktop with WSL, there was no cloud host
- Reachability of the 21 unfixed groups: not measured (see Triage). Proxy and PostgreSQL images: not scanned

## Remaining limitation
- Daemon-level authority is a residual risk: anyone who can use the Docker
  engine on this machine can bypass every container control and read the
  volumes. The engine is not rootless (`rootless_engine=no`), so a Docker engine user is effectively root on the host.
