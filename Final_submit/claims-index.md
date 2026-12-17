# claims-index.md

Docker Delivery Pack, "Campus Lost and Found" (campus lost-and-found register on the supplied `items` API).
Team repository: `GGekGek/docker-devops` (paths are relative to the repository root). Index written
2026-12-17 from the files in the repository; checksums are SHA-256 computed on those files.

Each claim has one row with: definition, test, primary evidence and checksum, result (`PASS`, `FAIL` or
`BLOCKED`), recovery or rollback, and limitation. UTC capture times and tool versions are inside each
evidence file (for example Docker 29.8.1, Compose 5.5.1 and Trivy 0.73.0 in `TD05/observation-facts.txt`).
Evidence from the teaching labs TD02-TD06 is reused; screenshots under `evidence/td1`-`td5` are supporting
illustrations only.

Honesty note: `BLOCKED` means the claim is not demonstrated. Nothing here is filled in to look complete.

## Summary

| ID | Claim | Result |
|---|---|---|
| C01 | Clean build from the declared commit | BLOCKED |
| C02 | Image identity by registry digest and OCI labels | PASS |
| C03 | Only the proxy is published on the host, on 127.0.0.1:8080 | PASS |
| C04 | Liveness stays process-only while readiness fails when PostgreSQL is unavailable | BLOCKED |
| C05 | A written record survives API-container recreation | PASS |
| C06 | Non-root, read-only root and dropped capabilities are active | PASS |
| C07 | Vulnerability findings are triaged, not hidden | BLOCKED |
| C08 | CI produces an immutable, scanned release candidate | BLOCKED |
| C09 | The release gate rejects a candidate with fixable HIGH findings | PASS |
| C10 | A deliberately failing release is detected and the previous release is restored; the record survives | PASS |
| C11 | A backup restores a record that was removed after the backup | BLOCKED |
| C12 | A named backup is checksummed and a restore is tested | PASS |
| C13 | Deployment accepts an immutable digest only | PASS |
| C14 | A release is approved by a reviewer other than the deployer | BLOCKED |
| C15 | The API logs to stdout | PASS |
| C16 | The API stops gracefully on SIGTERM | BLOCKED |
| C17 | No secret value or database dump is in the evidence | PASS |

## Claims

### C01 - Clean build from the declared commit

| Field | Value |
|---|---|
| Result | **BLOCKED** |
| Definition (path @ last commit) | `project_starter/Dockerfile` @ `532efe4` |
| Test | No rebuild from a clean checkout of the declared commit has been run for this pack. The two TD02 builds are supporting evidence only. |
| Primary evidence and checksum | `project_starter/evidence/TD02/build-first.txt` sha256 `19c493f87e652ead75e318b46e31336307688cb7d0288f8206be553f9b88f0d6`<br>`project_starter/evidence/TD02/build-second.txt` sha256 `fd261ce95bf75f7e8a2a38a393dad42eeefc919f708f2284b733bd47352e213e` |
| Recovery / rollback | n/a (no state change) |
| Limitation | Not demonstrated. Do not present this claim as proven. |

### C02 - Image identity by registry digest and OCI labels

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/Dockerfile` @ `532efe4`<br>`project_starter/compose.yaml` @ `599aadd` |
| Test | `scripts/td05-baseline.sh` (running container = release.env image = local image id) and the revision investigation. |
| Primary evidence and checksum | `project_starter/evidence/TD05/image-match.txt` sha256 `ceadb87793ac919ca8a8ba53b143ce6a22e249277d6321c6c29a89b6ced5ca1b`<br>`project_starter/evidence/TD05/image-revision-label.txt` sha256 `0fab7951a1f2917535ed60649d35f77bd03167086981a32f2798704ac5f600a7`<br>`project_starter/evidence/TD05/revision-investigation.txt` sha256 `b31d3aa38594fe4aad613dbc83ed3feba3d59dac12985ccd47a72e54b519bbf8` |
| Recovery / rollback | n/a |
| Limitation | The OCI revision label (`213a2ea...`) differs from the SHA recorded in TD02 (`a197aee...`); the investigation shows the record is an ancestor, the image was built later. The original check keeps failing and is not edited. |

### C03 - Only the proxy is published on the host, on 127.0.0.1:8080

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/compose.yaml` @ `599aadd` |
| Test | Regression check `only the proxy is published, on 127.0.0.1:8080` (`scripts/regression.sh`). |
| Primary evidence and checksum | `project_starter/evidence/TD04/ports.txt` sha256 `2c8d7f3f3aa4f46101e4391ba07b80db0baee4971f4b70ff29ccd939ec190f7b`<br>`project_starter/evidence/TD05/returned-hardened-regression.txt` sha256 `415ea52a37df54670468047b940230c82ae5eceb42ceaf6a8df2fef3f7208211` |
| Recovery / rollback | n/a |
| Limitation | Checked from the host with `docker compose port` style output; no external scan from another machine. |

### C04 - Liveness stays process-only while readiness fails when PostgreSQL is unavailable

| Field | Value |
|---|---|
| Result | **BLOCKED** |
| Definition (path @ last commit) | `project_starter/compose.yaml` @ `599aadd` |
| Test | `scripts/td04-incident-capture.sh`, `scripts/td04-diagnose.sh`. |
| Primary evidence and checksum | `project_starter/evidence/TD04/incident-PENDING.md` sha256 `6040316c376ba4b6964bc940170860f1f5b771f36283e1fc7b2117e6a0f5f0e9`<br>`project_starter/evidence/TD04/baseline-readyz.json` sha256 `f6f2fbdbfd4628ed4e379bad9102d6e719aee13a86e21efce5a436f9362789d6` |
| Recovery / rollback | The incident exercise was never executed; baseline readiness (HTTP 200 with PostgreSQL up) is the only observation. |
| Limitation | Not demonstrated. The failing-readiness half of the claim has no evidence. |

### C05 - A written record survives API-container recreation

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/compose.yaml` @ `599aadd`<br>`project_starter/scripts/td03-persist.sh` @ `1c44180` |
| Test | `scripts/td03-persist.sh` (insert marker, recreate containers, compare row and API item). |
| Primary evidence and checksum | `project_starter/evidence/TD03/persist/compare.txt` sha256 `0da862357be3119456ab5575f7299b9332d8e55ba01e0432c391fe86b82baf2e`<br>`project_starter/evidence/TD03/persist/marker.txt` sha256 `15d535b38b7ea1414f6af3beb1c29f7bd97419d961bf7ac40818c8da7e8b8708` |
| Recovery / rollback | The named volume `td03-postgres-data` was kept; no `down -v` was used. |
| Limitation | Recreation of the API and database containers, not loss of the Docker host or the volume. |

### C06 - Non-root, read-only root and dropped capabilities are active

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/compose.yaml` @ `599aadd` |
| Test | `scripts/td05-hardening-checks.sh`, `scripts/td05-denial-checks.sh`. |
| Primary evidence and checksum | `project_starter/evidence/TD05/hardening-checks.txt` sha256 `1b0e4e1786b874b535d81d41eb1ab72736ae9911f4566c0f07c21a3a8c95c15c`<br>`project_starter/evidence/TD05/denial-summary.txt` sha256 `69196af1a25f79a933df3996d348ffa7ff8ee72e25696aaf34d09681cf6d4275`<br>`project_starter/evidence/TD05/definition-diff.txt` sha256 `cdb85d4af5f926bd75d6941752dd2c729aeef675a9df576e91b948c6edcbcc1f` |
| Recovery / rollback | `scripts/td05-replay.sh` replays the known-good definition and returns to the hardened one (smoke and regression PASS). |
| Limitation | `hardening-checks.txt`: 0 failed. `denial-summary.txt` reports 1 FAIL: the write to the secret mount is refused with `Permission denied`, not the read-only error the check expected (inconclusive). PostgreSQL keeps a writable root and data volume by design. |

### C07 - Vulnerability findings are triaged, not hidden

| Field | Value |
|---|---|
| Result | **BLOCKED** |
| Definition (path @ last commit) | `project_starter/scripts/td05_triage_candidates.py` @ `cca8437` |
| Test | `scripts/td05-scan.sh`, `scripts/td05_triage_candidates.py`. |
| Primary evidence and checksum | `project_starter/evidence/TD05/TRIAGE.md` sha256 `460e54e3f1942115a9a07f19a732f4a2e47a4edbde3b9d8d90a01a261b31823e`<br>`project_starter/evidence/TD06/TRIAGE.md` sha256 `7e1ebd4cc765eeb3c35d95cd4a717b824d282be820b17632cf54f7914b374314`<br>`project_starter/evidence/TD05/vulnerabilities.json` sha256 `74db6240748dcb1a77e8121f0cf8cae459148939888be0338410549279af1017` |
| Recovery / rollback | n/a |
| Limitation | All 29 groups (TD05) and 8 groups (TD06) have a drafted disposition, but the owner has not confirmed it, and reachability of the 21 groups without a fix is `unknown`. Mark PASS only after both are done. Unfiltered counts (HIGH 61, MEDIUM 147, LOW 92, UNKNOWN 18) are kept. |

### C08 - CI produces an immutable, scanned release candidate

| Field | Value |
|---|---|
| Result | **BLOCKED** |
| Definition (path @ last commit) | `project_starter/ci/container-delivery.workflow.tmpl` @ `0605044`<br>`.github/workflows/container-delivery.yml` @ `0605044` |
| Test | `scripts/validate_delivery_policy.py`, `scripts/td06-policy-negative.sh`. |
| Primary evidence and checksum | `project_starter/evidence/TD06/ci-artifact/digest.txt` sha256 `ce064ba02a34c2add0b976ac38f0dfe266542d2ce029a9f24adbf17784b620da`<br>`project_starter/evidence/TD06/ci-artifact/gate-result.txt` sha256 `90e2e52b22daab85619e4f9b07296d7a1e5a95b5e710bf64037a01893174ee66`<br>`project_starter/evidence/TD06/ci-artifact/sbom.cdx.json` sha256 `dc413f4b69da8b1e8950320782c7bb7ba85761d65ce4a38042bc8fcbd1859b4f` |
| Recovery / rollback | n/a (no deployment in CI) |
| Limitation | The artifact in the repo is the first candidate, rejected by the gate. The later run 46657982206 on GitHub concluded success, but its `release-evidence` artifact has not been copied into this pack, so this claim has no local primary evidence for it yet. |

### C09 - The release gate rejects a candidate with fixable HIGH findings

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/ci/container-delivery.workflow.tmpl` @ `0605044`<br>`.github/workflows/container-delivery.yml` @ `0605044` |
| Test | CI run 46470231026 (gate exit code 1). This is a negative test. |
| Primary evidence and checksum | `project_starter/evidence/TD06/first-candidate/RESULT.md` sha256 `1db00e4eb8292ecf22b0c031e1e87a7e811f84c47575a54d8b4b43de4855d2f9`<br>`project_starter/evidence/TD06/first-candidate/gate-summary.txt` sha256 `3e12bd6e1c1b5690bac80ac141df5b3abfd8cc3ac562514650a389f7f5e88592`<br>`project_starter/evidence/TD06/first-candidate/ci-run.json` sha256 `30c359b0a82f432e158b6727ed6c9ed023120ad894967df49244b3fa6408df40` |
| Recovery / rollback | The candidate was not approved or deployed by the process; see C10 for a limitation. |
| Limitation | The gate checks fixed CRITICAL/HIGH findings only (`--ignore-unfixed`). |

### C10 - A deliberately failing release is detected and the previous release is restored; the record survives

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/scripts/deploy.sh` @ `01af61c`<br>`project_starter/scripts/rollback.sh` @ `01af61c`<br>`project_starter/scripts/final-demo-lostfound.sh` @ `52b164f` |
| Test | `scripts/final-demo-lostfound.sh <digest>`: deploy with a failing check, automatic recovery (`recovered=yes`), real deploy, `rollback.sh`, version and record checks. |
| Primary evidence and checksum | `project_starter/evidence/FINAL/demo-lostfound/20261201T141808Z/transcript.txt` sha256 `d452b2acd9aee891061422421e29bc6f85ee7527e1f72f4191e20f7170adc662`<br>`project_starter/evidence/FINAL/demo-lostfound/20261201T141808Z/tuesday-a-last-failure.env` sha256 `7c9b1ff7bfe818b531d8389714fb8921db248d2b06999cd228797a58e03dd866`<br>`project_starter/evidence/FINAL/demo-lostfound/20261201T141808Z/wednesday-version.json` sha256 `fe4def85a6f2ca3eeed4178b23318bf04252fc9530e1bfbedd1b44a39f27a129`<br>`project_starter/evidence/FINAL/demo-lostfound/20261201T141808Z/final-record.json` sha256 `77df176120316565f59b6c062b7fb111df83480b9ecbb9078a664b14cbf09b7a` |
| Recovery / rollback | `deploy.sh` recovered to the previous digest automatically; `rollback.sh` restored it on request; the item id 5 was identical before and after. |
| Limitation | The failure is FAULT-INJECTED (a post-deploy check that refuses only the candidate), not a broken image. The candidate used in this run is `sha256:52bf8bc32da8...` (revision `0605044...`), which is the candidate REJECTED by the gate in C09, not the later green CI image. The run was not approved by a reviewer (see C14). The first run directory `20261201T141037Z` used a wrong digest and is invalid. |

### C11 - A backup restores a record that was removed after the backup

| Field | Value |
|---|---|
| Result | **BLOCKED** |
| Definition (path @ last commit) | `project_starter/scripts/td03-backup.sh` @ `2835e5a` |
| Test | `scripts/td03-backup.sh`. |
| Primary evidence and checksum | `project_starter/evidence/TD03/backup/restored-items.txt` sha256 `a182a1c66700dd078776e6d9f77075f5de7e17673851a0bd634520e797d259ec`<br>`project_starter/evidence/TD03/backup/original-items.txt` sha256 `a182a1c66700dd078776e6d9f77075f5de7e17673851a0bd634520e797d259ec` |
| Recovery / rollback | Restore ran in a disposable container without network; the working database was not touched. |
| Limitation | The TD03 restore compares an unchanged dataset. A record deleted after the backup and then restored has not been demonstrated. |

### C12 - A named backup is checksummed and a restore is tested

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/scripts/td03-backup.sh` @ `2835e5a` |
| Test | `scripts/td03-backup.sh` (pg_dump -Fc, sha256, restore into an isolated container, fingerprint compare). |
| Primary evidence and checksum | `project_starter/evidence/TD03/backup/td03.dump.sha256` sha256 `cab2c87f6b5fba99b3554897959a0a00bd4746ee38201f72d9f8a3b3b7afea5e`<br>`project_starter/evidence/TD03/backup/pg_restore-output.txt` sha256 `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855`<br>`project_starter/evidence/TD03/backup/original-fingerprint.txt` sha256 `d267427f044fb5e376c0b5b33fa639f8073b8d2299ef6e367ee4652c701885b0`<br>`project_starter/evidence/TD03/backup/restored-fingerprint.txt` sha256 `d267427f044fb5e376c0b5b33fa639f8073b8d2299ef6e367ee4652c701885b0`<br>`project_starter/evidence/TD03/backup/restore-isolation.txt` sha256 `491c2b29d4330b8a910ba3bb4cd5a6515fd2aec6553e6bfb8ff2c1f82fe365f7` |
| Recovery / rollback | `docker compose down -v` is not used; the dump itself is not committed. |
| Limitation | The dump file stays outside Git; only its checksum and the comparison are kept. Restore time measured once (219 ms). |

### C13 - Deployment accepts an immutable digest only

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/scripts/lib-deploy.sh` @ `01af61c`<br>`project_starter/scripts/deploy.sh` @ `01af61c` |
| Test | `scripts/td06-baseline.sh` and the negative tests (mutable tag, no argument, two arguments). |
| Primary evidence and checksum | `project_starter/evidence/TD06/ref-validation.txt` sha256 `9bf9dd2941cf2898b13aabede58bf2cbc791de416e80de844f636699bb4d7f84`<br>`project_starter/evidence/TD06/mutable-rejected.txt` sha256 `c20e7535ab66e40b25de65d3f9b85b25e96ff71b89d3a790f0918b22bc5280fb`<br>`project_starter/evidence/TD06/no-argument-rejected.txt` sha256 `676513bbeb5ec71aa793f0e92801e12451e12afcacc81bdfe0c430289ce1bc89`<br>`project_starter/evidence/TD06/two-arguments-rejected.txt` sha256 `676513bbeb5ec71aa793f0e92801e12451e12afcacc81bdfe0c430289ce1bc89` |
| Recovery / rollback | Failed deployments leave the previous release in place (see C10). |
| Limitation | The pattern checks the format of the reference, not that the digest exists in the registry. |

### C14 - A release is approved by a reviewer other than the deployer

| Field | Value |
|---|---|
| Result | **BLOCKED** |
| Definition (path @ last commit) | `project_starter/scripts/deploy.sh` @ `01af61c` |
| Test | n/a |
| Primary evidence and checksum | `project_starter/evidence/TD06/APPROVAL.md` sha256 `2a92e27187e5b8364ff796118b27954845fb40bb5142819d8a8b7de4837eef31`<br>`project_starter/evidence/TD06/deploy-BLOCKED.md` sha256 `08d357e986303e2ff312bcf40dd9872964cc13de41964fc50095a4e795238ffc` |
| Recovery / rollback | n/a |
| Limitation | No second reviewer was available, so no release was approved. The deployments in C10 and the active image were made without approval; this is recorded and not hidden. |

### C15 - The API logs to stdout

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/app/logging_config.py` @ `a197aee`<br>`project_starter/gunicorn.conf.py` @ `a197aee` |
| Test | `docker compose logs` of the baseline. |
| Primary evidence and checksum | `project_starter/evidence/TD04/baseline-logs-delivery-api.txt` sha256 `b97d39203f7ba96430662c52ecdbf377a0a0c229aeb8f4eb0d00f5ce8f48dae2` |
| Recovery / rollback | n/a |
| Limitation | Only the presence of stdout logs is shown, not a retention or format policy. |

### C16 - The API stops gracefully on SIGTERM

| Field | Value |
|---|---|
| Result | **BLOCKED** |
| Definition (path @ last commit) | `project_starter/gunicorn.conf.py` @ `a197aee` |
| Test | n/a (no test written) |
| Primary evidence and checksum | `project_starter/evidence/TD04/ps-final.txt` sha256 `98da2ae872ba38d524e3e5d201f3529e8f3c179208fd319e326b26c30a833b6c` |
| Recovery / rollback | n/a |
| Limitation | No evidence of a SIGTERM test was found in the evidence directories. Exec-form Gunicorn is configured, but the behavior was not demonstrated. |

### C17 - No secret value or database dump is in the evidence

| Field | Value |
|---|---|
| Result | **PASS** |
| Definition (path @ last commit) | `project_starter/scripts/td05-denial-checks.sh` @ `599aadd` |
| Test | Secret scan of `evidence/` for the current password value (run on 2026-11-30). |
| Primary evidence and checksum | `project_starter/evidence/TD05/secret-evidence-scan.txt` sha256 `81b571155673bead02da029a20a6d701cfe8ca3f1b0f9fe3ab4170ddb2382553` |
| Recovery / rollback | n/a |
| Limitation | The scan covers the current password value only, at that date, in local evidence files. Evidence added later (TD06, FINAL, demo) was checked by hand and not by this scan; re-run it before submission. |

## Open items that change a result

1. C10 used the gate-rejected candidate `52bf8bc32da8...`, not the green CI image. Replay it with the digest of CI run 46657982206, then redeploy that digest so the active image is the one that passed the gate.
2. C01, C04, C11 and C16 need a demonstration (clean build, readiness failure without PostgreSQL, restore of a deleted record, SIGTERM stop).
3. C07 needs the owner's confirmation and the reachability of the 21 groups without a fix.
4. C08 needs the green run's `release-evidence` artifact saved under `project_starter/evidence/TD06/`.
5. C14 stays BLOCKED unless an authorised reviewer approves a release.

## Contribution and AI disclosure

Two-person team. The practical work (running commands, builds, deployments) was done by the student; Claude
(Anthropic) assisted with scripts, explanations and drafting of evidence files, and the student reviewed and
ran them. This section must be completed and confirmed by the team before submission.
