#!/usr/bin/env python3
"""Evaluate development readiness and strict release gates without publishing.

Development mode reports missing external evidence as DEV_READY with a pending
list, so local implementation can continue. Release mode keeps missing evidence
as BLOCKED and exits non-zero; it is the only mode suitable for publication.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path
from typing import Any

from check_external_evidence import load as load_external_evidence

ROOT = Path(__file__).resolve().parents[1]
REQUIRED_FILES = (
    "src/shared/ReleaseManifest.luau",
    "src/shared/FeatureFlags.luau",
    "tests/release.luau",
    "docs/release-runbook.md",
)
EXTERNAL_FLAGS = ("visits", "premiumCosmetics", "cozyAssets")
GATES = (
    ("MB-012-AC1", False, "local artifact and manifest checks"),
    ("MB-012-AC2", True, "desktop/mobile and real DataStore evidence"),
    ("MB-012-AC3", True, "multi-client and enabled social/premium evidence"),
    ("MB-012-AC4", True, "target-device performance profile"),
    ("MB-012-AC5", True, "exercised kill switch and rollback evidence"),
    ("MB-012-AC6", True, "human asset, safety, accessibility and moderation review"),
    ("MB-012-AC7", True, "Creator Analytics evidence"),
    ("MB-012-AC8", True, "explicit owner authorization"),
)


def source_digest() -> str:
    """Hash relevant release inputs in a stable path order."""
    digest = hashlib.sha256()
    paths = sorted(
        path
        for folder in (ROOT / "src", ROOT / "tests", ROOT / "tools", ROOT / "docs")
        if folder.is_dir()
        for path in folder.rglob("*")
        if path.is_file()
        and path.suffix in {".luau", ".py", ".md"}
        and ".git" not in path.parts
    )
    for path in paths:
        relative = path.relative_to(ROOT).as_posix().encode("utf-8")
        digest.update(len(relative).to_bytes(4, "big"))
        digest.update(relative)
        content = path.read_bytes()
        digest.update(len(content).to_bytes(8, "big"))
        digest.update(content)
    return digest.hexdigest()


def git_sha() -> str | None:
    try:
        result = subprocess.run(
            ["git", "rev-parse", "HEAD"],
            cwd=ROOT,
            check=True,
            capture_output=True,
            text=True,
        )
    except (OSError, subprocess.CalledProcessError):
        return None
    value = result.stdout.strip()
    return value if re.fullmatch(r"[0-9a-fA-F]{40}", value) else None


def flags() -> dict[str, bool]:
    path = ROOT / "src/shared/FeatureFlags.luau"
    if not path.is_file():
        return {}
    pattern = re.compile(r"^\s*([A-Za-z][A-Za-z0-9_]*)\s*=\s*(true|false)\s*,?\s*$")
    result: dict[str, bool] = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        match = pattern.match(line)
        if match:
            result[match.group(1)] = match.group(2) == "true"
    return result


def check_local_inputs() -> tuple[bool, list[str]]:
    missing = [name for name in REQUIRED_FILES if not (ROOT / name).is_file()]
    if missing:
        return False, [f"missing {name}" for name in missing]
    manifest = (ROOT / "src/shared/ReleaseManifest.luau").read_text(encoding="utf-8")
    required_tokens = ("MB-012-AC1", "BLOCKED", "NO-GO", "ownerAuthorized")
    absent = [token for token in required_tokens if token not in manifest]
    if absent:
        return False, [f"manifest missing {token}" for token in absent]
    return True, []


def evaluate(mode: str, evidence_path: Path | None = None) -> dict[str, Any]:
    local_ok, local_reasons = check_local_inputs()
    digest = source_digest()
    sha = git_sha()
    external_evidence, evidence_errors = (
        load_external_evidence(current_sha=sha)
        if evidence_path is None
        else load_external_evidence(evidence_path, current_sha=sha)
    )
    if external_evidence and not sha:
        evidence_errors.append("não foi possível vincular as evidências ao HEAD")
    evidence: list[dict[str, Any]] = []
    evidence.append(
        {
            "id": "MB-012-AC1",
            "status": "PASS" if local_ok else "FAIL",
            "external": False,
            "source": "check_release.py",
            "detail": (
                f"sha={sha or 'unavailable'} digest=sha256:{digest}"
                if local_ok
                else "; ".join(local_reasons)
            ),
        }
    )

    for gate_id, external, detail in GATES[1:]:
        item = external_evidence.get(gate_id)
        if item is not None and not evidence_errors:
            evidence.append(
                {
                    "id": gate_id,
                    "status": item["status"],
                    "external": external,
                    "source": item["source"],
                    "detail": item.get("detail", "external evidence recorded"),
                }
            )
        else:
            evidence.append(
                {
                    "id": gate_id,
                    "status": "BLOCKED",
                    "external": external,
                    "source": "unavailable in local mode",
                    "detail": detail,
                }
            )

    pending_external = [
        item["id"] for item in evidence if item.get("external") and item["status"] == "BLOCKED"
    ]
    configured = flags()
    unsafe_flags = [name for name in EXTERNAL_FLAGS if configured.get(name) is not False and pending_external]
    if unsafe_flags:
        evidence.append(
            {
                "id": "FLAG-SAFETY",
                "status": "FAIL",
                "external": False,
                "source": "FeatureFlags.luau",
                "detail": "flags sem homologação: " + ", ".join(unsafe_flags),
            }
        )
    if evidence_errors:
        evidence.append(
            {
                "id": "EXTERNAL-EVIDENCE",
                "status": "PENDING_EXTERNAL" if mode == "development" else "FAIL",
                "external": True,
                "source": "external.json",
                "detail": "; ".join(evidence_errors),
            }
        )

    local_failure = bool(unsafe_flags) or not local_ok
    strict_status = "NO-GO" if local_failure or evidence_errors else "BLOCKED" if pending_external else "GO"
    status = "DEV_READY" if mode == "development" and pending_external and not local_failure else strict_status
    return {
        "mode": mode,
        "status": status,
        "strictStatus": strict_status,
        "pendingExternal": pending_external,
        "releaseId": f"local:{sha[:12] if sha else digest[:12]}",
        "buildSha": sha,
        "buildDigest": f"sha256:{digest}",
        "evidence": evidence,
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--mode", choices=("development", "local", "release"), default="development")
    parser.add_argument("--json", action="store_true", dest="as_json")
    args = parser.parse_args(argv)
    result = evaluate(args.mode)
    if args.as_json:
        print(json.dumps(result, sort_keys=True))
    else:
        print(f"MiauBoom release gate ({result['mode']})")
        print(f"releaseId={result['releaseId']}")
        print(f"buildDigest={result['buildDigest']}")
        for item in result["evidence"]:
            print(f"{item['id']}: {item['status']} — {item['detail']}")
        if result["pendingExternal"]:
            print("PENDING_EXTERNAL=" + ",".join(result["pendingExternal"]))
        print(f"STATUS: {result['status']}")
    if result["status"] == "NO-GO":
        return 1
    if args.mode == "release" and result["status"] != "GO":
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
