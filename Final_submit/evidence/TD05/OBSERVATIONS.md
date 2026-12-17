# TD05 Observations

All values come from files under `evidence/TD05/` (mainly `observation-facts.txt`).
A step that was not run is marked BLOCKED with the reason.

## Environment
- UTC time of this write-up: <<utc_now>>
- Docker client/server: <<versions>>; Compose: <<version>>; rootless engine: <<yes/no>>

## Image identity
- Digest under review (`image-under-review.txt`): <<digest>>
- Digest in `release.env` and in the running API container: <<equal / differs>>
- OCI revision label vs recorded build SHA: <<what `revision-investigation.txt` and
  `revision-note.md` show; state that the original check kept failing if it did>>

## Scan
- Scanner image and database status (`scan-run.txt`, `trivy-version.txt`,
  stderr files): <<what the lines show; if freshness is not shown, say so>>
- SBOM and scan hashes: `scanner-artifacts.sha256`; `sha256sum -c` result:
  <<OK / failed>>
- Findings by severity (unfiltered, `scan-summary.txt`): <<counts as observed>>

## Triage (`TRIAGE.md`)
- Decision: <<component, disposition, owner>>; expiry or review date: <<YYYY-MM-DD>>
- Reachability evidence: <<files>>
- Limit: only the API image was scanned; proxy and PostgreSQL images: BLOCKED,
  not part of this step.

## Controls
- API and proxy: non-root, read-only root, `ALL` capabilities dropped, no new
  privileges (`runtime-controls.txt`, `api-identity.txt`, `proxy-identity.txt`,
  `hardening-checks.txt`): <<observed values>>
- PostgreSQL runs as the postgres uid with a writable data volume and a writable
  root (documented exception): `postgres-identity.txt`.
- Only the proxy is published, on loopback (`hardened-ps.txt`, `ports.txt`).

## Allowed and denied
- Allowed: `allowed-after-denial.txt` (smoke): <<result>>
- Denied: root write to `/app` refused with <<error text>>, exit code <<n>>
  (`root-write-denied.txt`); proxy and secret-mount writes: <<results>>
- Secret value not found in local evidence: `secret-evidence-scan.txt`: <<result>>

## Recovery (definition replay, not an image rollback)
- Known-good definition: <<known-good-sha.txt>>; hardened definition:
  <<hardened-sha.txt>>
- Differences explained: <<each line of `definition-diff.txt` and why>>
- Known-good smoke: <<result>> (`known-good-smoke.txt`); controls absent as
  expected (`known-good-controls.txt`).
- Return to hardened: smoke <<result>>, regression <<result>>
  (`returned-hardened-smoke.txt`, `returned-hardened-regression.txt`).
- Named data and secret volumes unchanged (`replay-volumes-*.txt`).

## Steps not run
- Cloud host firewall and SSH tunnel check: <<BLOCKED: this lab ran locally / the result>>
- <<any other step>>

## Remaining limitation
- Daemon-level authority is a residual risk: anyone who can use the Docker
  engine on this machine can bypass every container control and read the
  volumes. <<Add the rootless/rootful observation from `observation-facts.txt`.>>
