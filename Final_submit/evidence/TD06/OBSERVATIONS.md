# TD06 Observations

Generated from files under evidence/TD06. Values are read from those files. BLOCKED means the gate was not executed.

## Environment
- UTC time of this write-up: 2026-11-30T23:57:13Z
- Docker: client 29.8.1, server 29.8.1
- Evidence commit (HEAD): eb8d8cf07df5b68afd97f3e79a0aec2e8d4dd7dc. The release SHA below is the commit the candidate was built from; they can differ.

## Source, CI run and candidate
- Release SHA recorded: 0605044588b9e40f8e2baeaecf48b988cf106039
- CI run: https://github.com/GGekGek/docker-devops/actions/runs/46470231026, conclusion: failure, head sha equals the release SHA: yes
- Job results:
    job       : validate source and delivery definitions -> success
    job       : build, publish and document one candidate -> failure
       step   : Enforce the release gate -> failure
- Candidate D (the only candidate built): ghcr.io/ggekgek/docker-devops/delivery-api@sha256:52bf8bc32da8cbbaaa276375e2fc8bcec5482776762b13ae136e2a21735c96b2 ; source SHA in its artifact: 0605044588b9e40f8e2baeaecf48b988cf106039
- Previous release P: ghcr.io/ggekgek/docker-devops/delivery-api@sha256:ea91b7a0f3dea87fb1a040a650b5c1f0e8fe1d6cead71ce13e19a2e09be2945b

## Scan and SBOM
- Artifact checksums (candidate D): OK
    dc413f4b69da8b1e8950320782c7bb7ba85761d65ce4a38042bc8fcbd1859b4f  sbom.cdx.json
    597ebbaef4c05944ef09e7ca2c8e8d0ebda6850180eb6fee6c2bbddfffc1c6c3  vulnerabilities.json
- Release gate result: gate_exit_code=1
    unfiltered inventory by severity: {'HIGH': 61, 'LOW': 92, 'MEDIUM': 147, 'UNKNOWN': 18}
    gate findings: 8 in 8 component(s)
- Triage file: present, 49 placeholder(s) left
- The gate output is filtered to fixed CRITICAL and HIGH findings; the unfiltered inventory is the full list. HIGH findings without a fix are outside the gate by policy and stay in the inventory.

## Review and approval
- Reviewer decision: BLOCKED: no authorized reviewer other than the active deployer was available before the deadline.

## Deployment, regression and rollback
- BLOCKED (not executed): registry login on the Docker host, scripts/deploy.sh for a candidate, smoke and regression with D active, the regression failure demonstration, scripts/rollback.sh, and the regression after rollback.
- Reason: no approved candidate. D was rejected by the automated gate, and no authorized reviewer other than the deployer was available.
- Rollback trigger: BLOCKED (no deployment happened).
- Active image before the exercise (P): ghcr.io/ggekgek/docker-devops/delivery-api@sha256:ea91b7a0f3dea87fb1a040a650b5c1f0e8fe1d6cead71ce13e19a2e09be2945b
- Active image now: ghcr.io/ggekgek/docker-devops/delivery-api@sha256:ea91b7a0f3dea87fb1a040a650b5c1f0e8fe1d6cead71ce13e19a2e09be2945b ; unchanged: yes
- Baseline smoke and regression on P, before any candidate: completed (the baseline script runs under errexit and pipefail and reached BASELINE OK) (outputs: before-smoke.txt, before-regression.txt)

## What was verified
- The CI validate job succeeded (audit-run.txt).
- The CI publish job failed at the release gate step (audit-run.txt).
- The deployment scripts rejected a mutable tag, a missing argument, two arguments and a rollback without recorded state, and the running image was unchanged (baseline-run.txt, mutable-rejected.txt, ref-validation.txt).
- The delivery policy validator rejected 15 deliberately violated definitions (policy-negative.txt).
- The release gate returned exit code 1 for the candidate: fixed CRITICAL or HIGH findings exist (gate-summary.txt).

## Remaining limitations
- scripts/deploy.sh ran once for real, to deploy the locally built rebuild that is now P (evidence/TD06/p2-deploy.txt, deploy-state/history.log). It never deployed a CI-built approved candidate. scripts/rollback.sh never ran, so the failing-then-passing regression demonstration and the rollback itself are not evidenced here.
- P is that locally built rebuild, which exposes its revision. It was established by the deployer alone, without reviewer approval. The TD5 scan and SBOM describe the previous image (b727f306...); the scan of the active digest is in evidence/FINAL/scan-active.
- Their state layout (deploy-state/release-state.env, no --initialize option) differs from the course runbook text (deploy/state/..., --initialize); they need adapting before a real deployment.
- Identity of P (OCI revision against /version): IDENTITY: OK (the image exposes its revision)
- Application image rollback does not restore PostgreSQL data; no database restore was performed.
- Anyone who can use the Docker engine on this host controls every container and volume, whatever the container hardening.
