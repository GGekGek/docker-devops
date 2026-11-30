#!/usr/bin/env python3
"""Render ci/container-delivery.workflow.tmpl into <repo root>/.github/workflows/container-delivery.yml.
Action pins come from versions.env (ACTION_<NAME>_REPOSITORY / _TAG / _SHA); none is taken from memory.
Usage: render_workflow.py [--branch main] [--check]"""
import argparse
import pathlib
import re
import subprocess
import sys


def git(*args):
    return subprocess.check_output(["git", *args], text=True).strip()


ap = argparse.ArgumentParser()
ap.add_argument("--branch", default="main")
ap.add_argument("--check", action="store_true")
args = ap.parse_args()

root = pathlib.Path(git("rev-parse", "--show-toplevel"))
prefix = git("rev-parse", "--show-prefix")
workdir = prefix.rstrip("/") or "."

locks = {}
for line in open("versions.env", encoding="utf-8"):
    m = re.match(r"\s*(?:export\s+)?ACTION_([A-Z0-9_]+)_(REPOSITORY|TAG|SHA)=(\S+)", line)
    if m:
        locks.setdefault(m.group(1), {})[m.group(2)] = m.group(3).strip("\"'")
by_repo = {v["REPOSITORY"]: v for v in locks.values() if "REPOSITORY" in v}

missing = []


def sub(m):
    key = m.group(1)
    if key == "prefix":
        return prefix
    if key == "workdir":
        return workdir
    if key == "branch":
        return args.branch
    repo = key.split(":", 1)[1]
    lock = by_repo.get(repo)
    if not lock or not re.fullmatch(r"[0-9a-f]{40}", lock.get("SHA", "")):
        missing.append(repo)
        return "MISSING"
    return f"{repo}@{lock['SHA']} # {lock.get('TAG', '')}"


tmpl = open("ci/container-delivery.workflow.tmpl", encoding="utf-8").read()
out = re.sub(r"\{\{(prefix|workdir|branch|uses:[A-Za-z0-9._/-]+)\}\}", sub, tmpl)
if missing:
    sys.exit("BLOCKED: no pinned lock in versions.env for: " + ", ".join(sorted(set(missing))))

dest = root / ".github" / "workflows" / "container-delivery.yml"
if args.check:
    if not dest.exists() or dest.read_text(encoding="utf-8") != out:
        sys.exit("the committed workflow differs from the rendered template: run scripts/render_workflow.py")
    print("OK: the workflow matches the template")
else:
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text(out, encoding="utf-8")
    print("wrote", dest)
