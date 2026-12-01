# Incident exercise: pending

- I worked alone, so no partner introduced a reversible proxy-to-API fault.
- No genuine proxy failure was observed during this lab: the capture and
  diagnosis scripts ran against a healthy stack (HTTP 200 through the proxy,
  empty diff against the known-good revision).
- No incident evidence has been invented. Those healthy-stack outputs are kept
  under evidence/TD04/no-incident-check/ and are not failure evidence.
- Known-good revision: see known-good-sha.txt.
- Ready to run when a fault exists: scripts/td04-incident-capture.sh and
  scripts/td04-diagnose.sh.

## Repair step: pending
- There was no failure to diagnose, so no definition was edited and nothing was
  recreated as a repair. No repaired-* evidence files exist.
- The regression and smoke checks below were run on the healthy stack and are
  labelled as such (no incident), not as post-repair results.
