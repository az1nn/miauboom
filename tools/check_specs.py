"""Validate the Miau Boom backlog and Spec Kit feature discovery offline."""
import json
import os
from pathlib import Path
import re
import subprocess

root = Path(__file__).resolve().parents[1]
manifest = json.loads((root / "manifest.json").read_text(encoding="utf-8"))
features = manifest["specs"]
folders = {p for p in (root / "specs").iterdir() if p.is_dir()}
seen = set()
totals = dict(specs=len(features), requirements=0, acceptance_criteria=0, tasks=0)


def require(ok, message):
    if not ok:
        raise SystemExit(message)


for feature in features:
    key = feature["id"]
    folder = root / feature["directory"]
    require(re.fullmatch(r"MB-\d{3}", key) and key not in seen and folder in folders
            and folder.name.startswith(key[3:] + "-"), f"{key}: invalid ID or folder")
    require(set(feature["depends_on"]) <= seen, f"{key}: missing or unordered dependency")
    folders.remove(folder)
    seen.add(key)
    for name in ("spec", "plan", "tasks", "data-model", "contracts/README", "verification", "handoff"):
        path = folder / (name + ".md")
        require(path.is_file() and path.read_text(encoding="utf-8").strip(), str(path))
    spec = (folder / "spec.md").read_text(encoding="utf-8")
    tasks = (folder / "tasks.md").read_text(encoding="utf-8")
    groups = {
        "requirements": re.findall(r"^- \*\*(" + key + r"-FR\d+):", spec, re.M),
        "acceptance_criteria": re.findall(r"^\| (" + key + r"-AC\d+) \|", spec, re.M),
        "tasks": re.findall(r"^- \[[ xX]\] \*\*(" + key + r"-T\d+)\*\*", tasks, re.M),
    }
    for group, ids in groups.items():
        require(len(set(ids)) == len(ids) == feature[group] > 0, f"{key}: {group}, found {len(ids)}")
        totals[group] += len(ids)
    result = subprocess.check_output(
        ["bash", ".specify/scripts/bash/check-prerequisites.sh", "--require-tasks", "--include-tasks", "--json"],
        cwd=root, env=dict(os.environ, SPECIFY_FEATURE_DIRECTORY=str(folder)))
    data = json.loads(result)
    require(Path(data["FEATURE_DIR"]).resolve() == folder and "contracts/" in data["AVAILABLE_DOCS"],
            f"{key}: Spec Kit discovery failed")
require(not folders and totals == manifest["counts"], f"Unregistered folders {folders}, counts {totals}")
print("OK", totals)
