#!/usr/bin/env python3
"""Static safety checks for the delivery definitions (TD06 public requirements).
Usage:
  validate_delivery_policy.py workflow <workflow.yml>
  validate_delivery_policy.py compose  <compose.json>   (docker compose config --format json)
  validate_delivery_policy.py dockerfile <Dockerfile>
Exit 0 only if every requirement holds. The workflow check is line-oriented on purpose: no YAML
parser is locked in requirements-dev.txt, so it assumes the layout produced by render_workflow.py."""
import json
import re
import sys

violations = []


def bad(msg):
    violations.append(msg)


def indent_of(line):
    return len(line) - len(line.lstrip())


def children(lines, i):
    base = indent_of(lines[i])
    out = []
    for j in range(i + 1, len(lines)):
        s = lines[j].strip()
        if s and not s.startswith("#") and indent_of(lines[j]) <= base:
            break
        out.append((j + 1, lines[j]))
    return out


def check_workflow(path):
    text = open(path, encoding="utf-8").read()
    lines = text.splitlines()

    for n, line in enumerate(lines, 1):
        m = re.match(r"\s*(?:-\s+)?uses:\s*(\S+)", line)
        if m and not m.group(1).startswith("./"):
            if not re.fullmatch(r"[A-Za-z0-9._-]+/[A-Za-z0-9._/-]+@[0-9a-f]{40}", m.group(1)):
                bad(f"line {n}: action not pinned to a full commit SHA: {m.group(1)}")
        for s in re.finditer(r"secrets\.([A-Za-z0-9_]+)", line):
            if s.group(1) != "GITHUB_TOKEN":
                bad(f"line {n}: secret {s.group(1)} is referenced; only GITHUB_TOKEN is allowed in CI")
    if re.search(r"^\s*pull_request_target\s*:", text, re.M):
        bad("the pull_request_target trigger is forbidden")
    if re.search(r":latest\b", text):
        bad("a mutable :latest tag appears in the workflow")
    if re.search(r"\bssh(-agent|-keyscan|\s)|\bscp\s|appleboy|webfactory/ssh-agent|rsync\s+-e", text):
        bad("remote shell or host deployment tooling appears in the workflow")

    wf_perm = {}
    for i, l in enumerate(lines):
        if re.match(r"permissions:", l):
            rest = l.split(":", 1)[1].strip()
            if rest:
                wf_perm["*"] = rest
            for _, c in children(lines, i):
                k, _, v = c.strip().partition(":")
                wf_perm[k.strip()] = v.strip()
    if not wf_perm:
        bad("no workflow-level permissions block")
    for k, v in wf_perm.items():
        if v in ("write", "write-all"):
            bad(f"workflow-level permission {k}: {v} is too broad")

    ji = next((i for i, l in enumerate(lines) if re.match(r"jobs:\s*$", l)), None)
    if ji is None:
        bad("no jobs section")
        return
    jobs = {}
    for n, l in children(lines, ji):
        if indent_of(l) == 2 and l.strip().endswith(":") and not l.strip().startswith("#"):
            jobs[l.strip()[:-1]] = children(lines, n - 1)

    for name, kids in jobs.items():
        body = "\n".join(l for _, l in kids)
        perms = {}
        for n, l in kids:
            if indent_of(l) == 4 and l.strip().startswith("permissions:"):
                for _, c in children(lines, n - 1):
                    k, _, v = c.strip().partition(":")
                    perms[k.strip()] = v.strip()
        for k, v in perms.items():
            if v in ("write", "write-all") and not (k == "packages" and name == "publish"):
                bad(f"job {name} grants {k}: {v}; only the publish job may write packages")
        if name != "publish":
            if re.search(r"docker push|docker login", body):
                bad(f"job {name} pushes or logs in to a registry; only the publish job may")
            if "GITHUB_TOKEN" in body:
                bad(f"job {name} uses GITHUB_TOKEN; only the publish job may")

    pub = jobs.get("publish")
    if pub is None:
        bad("no publish job")
    else:
        body = "\n".join(l for _, l in pub)
        cond = next((l.strip() for _, l in pub if indent_of(l) == 4 and l.strip().startswith("if:")), "")
        if "github.event_name == 'push'" not in cond:
            bad("the publish job is not restricted to push events (pull requests must not publish)")
        if not re.search(r"^    needs:\s*validate", body, re.M):
            bad("the publish job does not depend on the validate job")
        pp = {}
        for n, l in pub:
            if indent_of(l) == 4 and l.strip().startswith("permissions:"):
                for _, c in children(lines, n - 1):
                    k, _, v = c.strip().partition(":")
                    pp[k.strip()] = v.strip()
        if pp.get("packages") != "write":
            bad("the publish job lacks packages: write")
        for pat, what in [
            (r"docker push", "push the candidate image"),
            (r"digest", "resolve the registry digest"),
            (r"GIT_SHA=\$\{?GITHUB_SHA", "build from the full workflow SHA"),
            (r"--format cyclonedx", "create a CycloneDX SBOM"),
            (r"--scanners vuln", "create a vulnerability result"),
            (r"upload-artifact@", "upload the evidence artifact"),
        ]:
            if not re.search(pat, body):
                bad(f"the publish job does not {what}")

    for i, l in enumerate(lines):
        if re.match(r"\s*(?:-\s+)?uses:\s*actions/checkout@", l):
            base = indent_of(l)
            j = i + 1
            while j < len(lines) and (not lines[j].strip() or indent_of(lines[j]) >= base):
                j += 1
            if not re.search(r"persist-credentials:\s*false", "\n".join(lines[i:j])):
                bad(f"line {i + 1}: checkout keeps credentials (set persist-credentials: false)")


def check_compose(path):
    m = json.load(open(path, encoding="utf-8"))
    svcs = m.get("services", {})
    if set(svcs) != {"proxy", "delivery-api", "postgres"}:
        bad(f"unexpected services: {sorted(svcs)}")
    published = [(n, p) for n, s in svcs.items() for p in (s.get("ports") or [])]
    if len(published) != 1 or published[0][0] != "proxy" or published[0][1].get("host_ip") != "127.0.0.1":
        bad(f"host publication must be exactly the proxy on 127.0.0.1, found {published}")
    nets = m.get("networks", {})
    for n, s in svcs.items():
        env = s.get("environment") or {}
        if "POSTGRES_PASSWORD" in env:
            bad(f"service {n} passes POSTGRES_PASSWORD in the environment")
        if n in ("delivery-api", "postgres") and "POSTGRES_PASSWORD_FILE" not in env:
            bad(f"service {n} has no POSTGRES_PASSWORD_FILE")
        if str(s.get("user", "")).split(":")[0] in ("", "0", "root"):
            bad(f"service {n} has no non-root user")
        if "ALL" not in (s.get("cap_drop") or []) or s.get("cap_add"):
            bad(f"service {n} must drop ALL capabilities and add none")
        if not any("no-new-privileges" in o for o in (s.get("security_opt") or [])):
            bad(f"service {n} lacks no-new-privileges")
        if s.get("privileged") or s.get("network_mode") == "host":
            bad(f"service {n} is privileged or uses host networking")
        for k in ("mem_limit", "memswap_limit", "cpus", "pids_limit"):
            if not s.get(k):
                bad(f"service {n} has no {k}")
        if "@sha256:" not in str(s.get("image", "")):
            bad(f"service {n} image is not pinned by digest")
        vols = s.get("volumes") or []
        if any("docker.sock" in str(v.get("source", "")) for v in vols):
            bad(f"service {n} mounts the Docker socket")
        secret = [v for v in vols if v.get("target") == "/run/secrets"]
        if n == "proxy" and secret:
            bad("the proxy mounts the secret directory")
        if n in ("delivery-api", "postgres") and not (secret and all(v.get("read_only") for v in secret)):
            bad(f"service {n} must mount /run/secrets read-only")
        if n in ("proxy", "delivery-api") and s.get("read_only") is not True:
            bad(f"service {n} must have a read-only root filesystem")
    pg = set((svcs.get("postgres", {}).get("networks") or {}))
    px = set((svcs.get("proxy", {}).get("networks") or {}))
    if pg & px:
        bad("proxy and postgres share a network")
    for net in pg:
        if not nets.get(net, {}).get("internal"):
            bad(f"postgres is attached to the non-internal network {net}")
    vols = m.get("volumes", {})
    if sorted(v.get("name", "") for v in vols.values()) != ["td03-postgres-data", "td03-postgres-secret"] \
            or not all(v.get("external") for v in vols.values()):
        bad("the named data and secret volumes must be the preserved external TD3 volumes")


def check_dockerfile(path):
    t = open(path, encoding="utf-8").read()
    if not re.search(r"^ARG PYTHON_IMAGE=\S+@sha256:[0-9a-f]{64}", t, re.M):
        bad("the base image ARG is not digest-pinned")
    users = re.findall(r"^USER\s+(\S+)", t, re.M)
    if not users or users[-1].split(":")[0] in ("root", "0"):
        bad("the final USER is missing or root")
    if not re.search(r"^HEALTHCHECK\s", t, re.M):
        bad("no HEALTHCHECK")
    if not re.search(r"org\.opencontainers\.image\.revision", t):
        bad("no OCI revision label")
    if not re.search(r"^ENV\s.*\bGIT_SHA=", t, re.M):
        bad("GIT_SHA is not exposed in the image environment, so /version cannot report the revision")
    if re.search(r"^FROM\s+\S+:latest\b", t, re.M):
        bad("FROM uses :latest")
    if re.search(r"chmod\s+(-R\s+)?0?777", t):
        bad("chmod 777 appears in the Dockerfile")


def main(argv):
    modes = {"workflow": check_workflow, "compose": check_compose, "dockerfile": check_dockerfile}
    if len(argv) != 3 or argv[1] not in modes:
        print(__doc__)
        return 2
    modes[argv[1]](argv[2])
    if violations:
        for v in violations:
            print("VIOLATION:", v, file=sys.stderr)
        print(f"REJECTED: {len(violations)} violation(s) in the {argv[1]} definition", file=sys.stderr)
        return 1
    print(f"OK: the {argv[1]} definition satisfies the checked requirements")
    return 0


sys.exit(main(sys.argv))
