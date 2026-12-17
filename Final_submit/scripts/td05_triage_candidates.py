#!/usr/bin/env python3
"""List triage candidates from the unfiltered Trivy JSON and write a TRIAGE skeleton.
Facts come from the scan files; every judgement field stays as <<...>>."""
import collections
import json

OUT = "evidence/TD05"
vul = json.load(open(OUT + "/vulnerabilities.json"))
sbom = json.load(open(OUT + "/sbom.cdx.json"))

findings = []
for r in vul.get("Results") or []:
    for v in r.get("Vulnerabilities") or []:
        findings.append({
            "target": r.get("Target", ""),
            "class": r.get("Class", ""),
            "id": v.get("VulnerabilityID", ""),
            "pkg": v.get("PkgName", ""),
            "installed": v.get("InstalledVersion", ""),
            "fixed": v.get("FixedVersion", "") or "",
            "severity": v.get("Severity", "UNKNOWN"),
            "status": v.get("Status", ""),
        })

print("scan artifact:", vul.get("ArtifactName"))
print("findings by severity:", dict(collections.Counter(f["severity"] for f in findings)))


def pick(*sev):
    return [f for f in findings if f["severity"] in sev]


if pick("CRITICAL", "HIGH"):
    mode = "HIGH/CRITICAL: every group below must be triaged"
    chosen = pick("CRITICAL", "HIGH")
elif pick("MEDIUM"):
    mode = "MEDIUM: no High/Critical finding, choose TWO groups below"
    chosen = pick("MEDIUM")
else:
    mode = "NONE: choose TWO significant SBOM components"
    chosen = []
print("mode:", mode)

groups = collections.OrderedDict()
for f in chosen:
    key = (f["pkg"], f["installed"], f["fixed"], f["class"], f["target"])
    groups.setdefault(key, []).append(f)

lines = [
    "# Triage skeleton",
    "",
    "Facts below come from evidence/TD05/vulnerabilities.json and sbom.cdx.json.",
    "Judgement fields are left as <<...>> on purpose.",
    f"Scan artifact: {vul.get('ArtifactName')}",
    f"Mode: {mode}",
    "",
]
for (pkg, installed, fixed, cls, target), items in groups.items():
    ids = sorted({i["id"] for i in items})
    sev = sorted({i["severity"] for i in items})
    status = sorted({i["status"] for i in items if i["status"]})
    print(f"- {pkg} {installed} -> fix: {fixed or 'none recorded'} | {','.join(sev)} | {cls} | {len(ids)} id(s): {', '.join(ids[:4])}")
    lines += [
        f"## {pkg} {installed}",
        f"- Severity and identifiers: {', '.join(sev)}; {', '.join(ids)}",
        f"- Class and target: {cls}; {target}",
        f"- Fix version: {fixed or 'no fix recorded by the scanner'}; scanner status: {', '.join(status) or 'not given'}",
        "- Reached by this workload: <<yes / no / unknown, with the evidence file>>",
        "- Attacker path: <<who can send what to which component>>",
        "- Disposition: <<rebuild | mitigate | time-bounded accept>>",
        "- Owner: <<name>>",
        "- Review date: <<YYYY-MM-DD>>",
        "- Residual risk: <<what remains after the disposition>>",
        "- Evidence: <<files under evidence/TD05>>",
        "",
    ]

if not chosen:
    comps = sbom.get("components") or []
    print(f"SBOM components: {len(comps)}")
    for c in comps[:60]:
        print(f"- {c.get('type')}: {c.get('name')} {c.get('version')}")
    lines += [
        "## Component 1 (choose a significant one from the SBOM list)",
        "- Component and version: <<name version>>",
        "- Role in this workload: <<why it matters>>",
        "- Why no selected CVE appeared: <<scanner database scope, package class covered, evidence file>>",
        "- Limit: absence from the scan is not proof that the component has no flaw.",
        "",
        "## Component 2",
        "- Component and version: <<name version>>",
        "- Role in this workload: <<why it matters>>",
        "- Why no selected CVE appeared: <<...>>",
        "",
    ]

open(OUT + "/TRIAGE.skeleton.md", "w").write("\n".join(lines) + "\n")
print("skeleton written to", OUT + "/TRIAGE.skeleton.md")
