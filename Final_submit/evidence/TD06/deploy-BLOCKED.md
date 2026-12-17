# Deployment step: BLOCKED (not run)

Precondition failed: the approval check of this step.
- evidence/TD06/APPROVAL.md records BLOCKED: no authorized reviewer other than the active deployer
  was available before the deadline, so there is no decision=APPROVED for any candidate.
- The only candidate built (run 46470231026, head sha 0605044588b9e40f8e2baeaecf48b988cf106039)
  was rejected by the automated release gate (see first-candidate/RESULT.md).

Not run because of this: registry login on the Docker host, scripts/deploy.sh for a candidate digest,
the after-deployment smoke and regression, and the active-release record.
No candidate was pulled or activated. The running API image is unchanged.

## Clarification (added later)
- "No candidate was pulled or activated" refers to the CI-built candidate D, which the release gate rejected.
- The image running now is the locally built rebuild that exposes its revision (revision
  37da16ceb76e77b1553e1c711f134bd94b5a0fe4, version 0.3.0). It was deployed earlier by scripts/deploy.sh
  (evidence/TD06/p2-deploy.txt, deploy-state/history.log) and is recorded as P in previous-release.txt.
  It was established by the deployer alone, without reviewer approval.
