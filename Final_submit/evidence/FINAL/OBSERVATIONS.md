# Final observations

Facts read at the time of writing. Review this file before keeping it.

- UTC time: 2026-11-30T23:57:16Z
- Docker: client 29.8.1, server 29.8.1
- Active digest: ghcr.io/ggekgek/docker-devops/delivery-api@sha256:ea91b7a0f3dea87fb1a040a650b5c1f0e8fe1d6cead71ce13e19a2e09be2945b
- OCI revision label of the active image: 37da16ceb76e77b1553e1c711f134bd94b5a0fe4
- SBOM in the pack: the SBOM generated for this active digest (evidence/FINAL/scan-active), sha256 5a62a73e0495f50c8f95d2a795051179e01555ec02229e1009c26760a69e5918
- Definition commit (HEAD): eb8d8cf07df5b68afd97f3e79a0aec2e8d4dd7dc. It can be newer than the source revision of the active image.
- Integrated smoke exit code: 0; integrated regression exit code: 0
- Active image unchanged by these tests: yes
- Recovery status: the deployment, rollback and regression-after-rollback gates were BLOCKED (no approved candidate; see evidence/TD06/APPROVAL.md and deploy-BLOCKED.md). The runtime was never rolled back.
- Remaining limitation: deploy.sh deployed this image once, from a local build, without reviewer approval; rollback.sh never ran and no CI-built candidate was deployed. Identity of the active image: IDENTITY: OK (the image exposes its revision)
