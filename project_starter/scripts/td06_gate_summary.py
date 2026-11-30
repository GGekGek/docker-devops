#!/usr/bin/env python3
"""Summarise the release-gate findings and write a triage skeleton (judgement fields left empty).
Usage: td06_gate_summary.py <directory with gate-critical-high-fixed.json and vulnerabilities.json>"""
import collections
import json
import sys

d = sys.argv[1]
gate = json.load(open(d + "/gate-critical-high-fixed.json"))
full = json.load(open(d + "/vulnerabilities.json"))

full_sev = collections.Counter(
    v.get("Severity", "UNKNOWN") for r in (full.get("Results") or []) for v in (r.get("Vulnerabilities") or [])
)
print("unfiltered inventory by severity:", dict(full_sev))

groups = collections.OrderedDict()
for r in gate.get("Results") or []:
    for v in r.get("Vulnerabilities") or []:
        key = (v["PkgName"], v["InstalledVersion"], v.get("FixedVersion", ""), r.get("Class", ""), r.get("Target", ""))
        groups.setdefault(key, []).append((v["Severity"], v["VulnerabilityID"]))
print(f"gate findings: {sum(len(x) for x in groups.values())} in {len(groups)} component(s)")

lines = ["# Triage skeleton (release candidate)", "",
         "Facts come from gate-critical-high-fixed.json; judgement fields stay as <<...>>.", ""]
for (pkg, installed, fixed, cls, target), items in groups.items():
    sev = sorted({s for s, _ in items})
    ids = sorted({i for _, i in items})
    print(f"- {pkg} {installed} -> fix {fixed or '?'} | {','.join(sev)} | {cls} | {target} | {len(ids)} id(s): {', '.join(ids[:3])}")
    lines += [f"## {pkg} {installed}",
              f"- Severity and identifiers: {', '.join(sev)}; {', '.join(ids)}",
              f"- Class and target: {cls}; {target}",
              f"- Fix version: {fixed or 'not given'}",
              "- Reached by this workload: <<yes / no / unknown, with the evidence>>",
              "- Attacker path: <<who can send what to which component>>",
              "- Disposition: <<rebuild | mitigate | time-bounded accept>>",
              "- Owner: <<name>>",
              "- Review date: <<YYYY-MM-DD>>",
              "- Residual risk: <<what remains after the disposition>>",
              ""]
open(d + "/TRIAGE.skeleton.md", "w").write("\n".join(lines) + "\n")
print("skeleton written to", d + "/TRIAGE.skeleton.md")
