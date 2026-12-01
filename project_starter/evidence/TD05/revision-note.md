# Revision mismatch note

- evidence/TD02/release-sha.txt (kept unchanged, copy in release-sha.initial.txt)
  records <<recorded SHA>>.
- The running image's OCI revision label is <<label SHA>>
  (image-revision-label.txt).
- Relationship in the Git history: <<what the investigation showed>>.
- The files that go into the image are <<identical / different>> between the
  label commit and HEAD.
- Consequence: <<for example, the image matches the current source; the TD02
  record is stale, not the image>>.
- The original check (label equals recorded SHA) keeps failing and is kept as
  evidence. A second check (source equivalence) was added next to it.
