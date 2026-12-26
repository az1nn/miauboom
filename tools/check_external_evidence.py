#!/usr/bin/env python3
"""Validate signed-by-build external release evidence without inventing PASS."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]
EVIDENCE_PATH = ROOT / "evidence" / "external.json"
REQUIRED_CHECKS = {
    "MB-012-AC2": {"criticalJourney", "reconnectDuringChoose", "realDataStore", "noProductionData"},
    "MB-012-AC3": {"multiClientIsolation", "socialWhenEnabled", "premiumWhenEnabled"},
    "MB-012-AC4": {"realTargetDevice", "budgetApproved", "performanceWithinBudget"},
    "MB-012-AC5": {"killSwitch", "rollback", "ownershipPreserved", "schemaPreserved"},
    "MB-012-AC6": {"assetsAndLicenses", "childSafety", "accessibility", "classification", "storeAssets"},
    "MB-012-AC7": {"creatorAnalytics", "funnelAndCohorts", "sampleMinimum", "privacyAndResponse"},
    "MB-012-AC8": {"ownerAuthorized", "revisionVerified", "environmentAndScopeVerified"},
}
STATUSES = {"PASS", "BLOCKED"}


def _non_empty(value: Any, maximum: int = 256) -> bool:
    return isinstance(value, str) and 0 < len(value) <= maximum


def _sha(value: Any) -> bool:
    return isinstance(value, str) and re.fullmatch(r"[0-9a-fA-F]{40}", value) is not None


def _artifact_exists(value: Any) -> bool:
    if not isinstance(value, str) or value.startswith(("http://", "https://")):
        return False
    path = (ROOT / value).resolve()
    return path.is_file() and (path == ROOT or ROOT in path.parents)


def validate(data: Any, current_sha: str | None = None) -> tuple[dict[str, dict[str, Any]], list[str]]:
    if not isinstance(data, dict):
        return {}, ["evidence root must be an object"]
    if data.get("schemaVersion") != 1:
        return {}, ["schemaVersion must be 1"]
    if not _non_empty(data.get("environment"), 128):
        return {}, ["environment is required"]
    if not _sha(data.get("buildSha")):
        return {}, ["buildSha must be a 40-character SHA"]
    if current_sha and data["buildSha"].lower() != current_sha.lower():
        return {}, ["buildSha does not match HEAD"]
    if not _non_empty(data.get("recordedAt"), 64):
        return {}, ["recordedAt is required"]
    gates = data.get("gates")
    if not isinstance(gates, dict):
        return {}, ["gates must be an object"]

    result: dict[str, dict[str, Any]] = {}
    errors: list[str] = []
    for gate_id, item in gates.items():
        if gate_id not in REQUIRED_CHECKS:
            errors.append(f"unknown gate: {gate_id}")
            continue
        if not isinstance(item, dict):
            errors.append(f"{gate_id}: evidence must be an object")
            continue
        status = item.get("status")
        if status not in STATUSES:
            errors.append(f"{gate_id}: status must be PASS or BLOCKED")
            continue
        if not _non_empty(item.get("source"), 256):
            errors.append(f"{gate_id}: source is required")
        if not _non_empty(item.get("recordedAt"), 64):
            errors.append(f"{gate_id}: recordedAt is required")
        if not _non_empty(item.get("environment"), 128):
            errors.append(f"{gate_id}: environment is required")
        if status == "PASS":
            artifacts = item.get("artifacts")
            if not isinstance(artifacts, list) or not artifacts or not all(_artifact_exists(path) for path in artifacts):
                errors.append(f"{gate_id}: PASS requires existing repository artifacts")
            checks = item.get("checks")
            if not isinstance(checks, dict) or any(value is not True for value in checks.values()):
                errors.append(f"{gate_id}: PASS requires all checks=true")
            else:
                missing = REQUIRED_CHECKS[gate_id] - checks.keys()
                if missing:
                    errors.append(f"{gate_id}: PASS missing required checks: {', '.join(sorted(missing))}")
        elif not _non_empty(item.get("reason"), 512):
            errors.append(f"{gate_id}: BLOCKED requires reason")
        result[gate_id] = item
    return result, errors


def load(path: Path = EVIDENCE_PATH, current_sha: str | None = None) -> tuple[dict[str, dict[str, Any]], list[str]]:
    if not path.is_file():
        return {}, []
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, UnicodeError, json.JSONDecodeError) as error:
        return {}, [f"cannot read {path.name}: {error}"]
    return validate(data, current_sha)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--path", type=Path, default=EVIDENCE_PATH)
    parser.add_argument("--sha", default=None)
    args = parser.parse_args()
    evidence, errors = load(args.path, args.sha)
    if errors:
        for error in errors:
            print(f"FAIL: {error}")
        return 1
    if not evidence:
        print("BLOCKED: evidence/external.json is absent")
        return 0
    for gate_id in sorted(evidence):
        print(f"{gate_id}: {evidence[gate_id]['status']}")
    print("PASS: external evidence schema is valid")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
