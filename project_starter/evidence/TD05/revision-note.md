# Revision mismatch note

- evidence/TD02/release-sha.txt (kept unchanged, copy in release-sha.initial.txt)
  records `a197aee7b4dbc0f1a06514d638f91f15117ab881`.
- The running image's OCI revision label is `213a2ea12d8ce7f5f7a3a591ac698376a3e876f1`
  (image-revision-label.txt).
- Relationship in the Git history: the recorded SHA is an ancestor of the label commit, so the image was built
  LATER than the record (3 commits in between: Zone.Identifier cleanup, copy of the
  application package, multi-stage Dockerfile; `revision-investigation.txt`).
- The files that go into the image are different, but only slightly: the Dockerfile changed by one line and the
  `Zone.Identifier` files were removed (`revision-investigation.txt`). I did not rebuild to prove
  equivalence of the image contents.
- Consequence: the TD02 record (`release-sha.txt`) is stale, not the image: the image carries a
  newer, valid commit. The label is the revision that was actually built.
- The original check (label equals recorded SHA) keeps failing and is kept as
  evidence. A second check (source equivalence) was added next to it.
