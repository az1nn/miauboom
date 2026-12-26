#!/usr/bin/env python3
"""Validate that every Spec Kit acceptance criterion has local evidence and/or an external pending gate."""
from __future__ import annotations

import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AC_PATTERN = re.compile(r"^\| (MB-\d{3}-AC\d+) \|")

LOCAL_TESTS = {
    "MB-001": ["tools/verify.py", "tests/ac2_harness.luau", "tests/save.luau", "tests/schema.luau", "tests/session_commands.luau", "tests/session_writer.luau"],
    "MB-002": ["tests/telemetry.luau", "tests/telemetry_funnel.luau"],
    "MB-003": ["tests/care.luau", "tests/care_config.luau", "tests/session_commands.luau"],
    "MB-004": ["tests/personalities.luau", "tests/session_commands.luau"],
    "MB-005": ["tests/progress.luau", "tests/boom.luau", "tests/session_commands.luau"],
    "MB-006": ["tests/ftue.luau", "tests/session_commands.luau"],
    "MB-007": ["tests/skills.luau", "tests/progress.luau"],
    "MB-008": ["tests/lineage.luau", "tests/boom.luau"],
    "MB-009": ["tests/inventory.luau", "tests/boom.luau"],
    "MB-010": ["tests/visits.luau", "tests/ac3_harness.luau", "tests/runtime_features.luau"],
    "MB-011": ["tests/receipts.luau"],
    "MB-012": ["tests/release.luau", "tests/test_release_modes.py", "tools/check_release.py"],
    "MB-013": ["tests/cozy.luau", "tests/session_commands.luau", "tests/runtime_features.luau"],
    "MB-014": ["tests/care.luau", "tests/cozy.luau", "tests/client_session.luau", "tests/session_commands.luau", "tests/boom.luau", "tools/verify.py"],
}

EXTERNAL = {
    "MB-001": {2: "Studio two-client isolation", 3: "real DataStore reconnect during choose", 4: "real DataStore failure/conflict", 5: "published Roblox TextService", 6: "real mobile layout and keyboard", 7: "private shutdown and rejoin"},
    "MB-002": {4: "Creator Analytics export", 5: "audited native analytics sink", 6: "reviewed cohort dashboard"},
    "MB-003": {1: "real hotspot and accessible input", 5: "real drag/mobile collision feedback", 7: "portrait/landscape and reduced-motion device check"},
    "MB-004": {1: "five-personality visual playtest", 4: "real animation interruption", 5: "adversarial Roblox client session"},
    "MB-005": {4: "real BOOM/reduced-motion presentation", 5: "portrait/landscape Studio fit", 7: "playtest duration review"},
    "MB-006": {1: "new-player UX playtest", 4: "mobile accessibility and keyboard", 5: "real reduced-motion and sound review", 6: "Creator Analytics funnel and review"},
    "MB-007": {5: "D07 product decision ratification", 7: "rendered localization review"},
    "MB-008": {6: "production persistence stress budget", 7: "real DataStore migration failure", 8: "catalog release review"},
    "MB-009": {3: "real DataStore restore", 5: "mobile placement", 7: "real DataStore concurrency"},
    "MB-010": {1: "private Roblox authorization", 2: "private adversarial multi-client", 3: "disconnect/revoke multi-client", 4: "private shared VFX", 5: "private two-client coop", 6: "native moderation/age controls", 7: "2/4/8-player mobile performance", 8: "solo private playtest"},
    "MB-011": {1: "free Roblox social E2E", 2: "real native purchase", 3: "real receipt/DataStore", 4: "real entitlement service", 6: "real flag-off/rejoin", 7: "policy and owner authorization"},
    "MB-012": {2: "desktop/mobile real DataStore", 3: "private multi-client", 4: "target device profile", 5: "real kill switch/rollback", 6: "human safety/assets review", 7: "Creator Analytics", 8: "owner authorization"},
    "MB-013": {2: "authorized Roblox asset IDs", 3: "real client captures", 4: "real variants/poses", 5: "real icon/client captures", 6: "Studio hotspot evidence", 7: "Studio/reconnect visuals", 8: "Android portrait/landscape", 9: "Studio failure fallback", 10: "device performance and ART/INSPECTOR"},
    "MB-014": {1: "Studio/mobile scene fit and care targets", 2: "real focus, touch, native keyboard, sound and motion accessibility", 3: "Studio contextual overlays and blocked underlying input", 4: "Studio/mobile 3D BOOM choice, preview and reconnect", 5: "Studio command count and authoritative feedback", 6: "real Roblox atlas rendering and usable 3D fallback"},
}


def criteria() -> list[str]:
    found: list[str] = []
    for path in sorted((ROOT / "specs").glob("*/spec.md")):
        for line in path.read_text(encoding="utf-8").splitlines():
            match = AC_PATTERN.match(line)
            if match:
                found.append(match.group(1))
    return found


def build() -> tuple[list[dict[str, object]], list[str]]:
    errors: list[str] = []
    rows: list[dict[str, object]] = []
    seen: set[str] = set()
    for criterion in criteria():
        if criterion in seen:
            errors.append(f"duplicate criterion: {criterion}")
            continue
        seen.add(criterion)
        spec, suffix = criterion.split("-AC")
        number = int(suffix)
        tests = LOCAL_TESTS.get(spec, [])
        missing = [path for path in tests if not (ROOT / path).is_file()]
        if not tests:
            errors.append(f"{criterion}: no local evidence mapping")
        errors.extend(f"{criterion}: missing mapped evidence {path}" for path in missing)
        external = EXTERNAL.get(spec, {}).get(number)
        rows.append({
            "criterion": criterion,
            "local": tests,
            "status": "LOCAL_AND_EXTERNAL_PENDING" if external else "LOCAL",
            "externalPending": external,
        })
    manifest = json.loads((ROOT / "manifest.json").read_text(encoding="utf-8"))
    expected = manifest["counts"]["acceptance_criteria"]
    if len(rows) != expected:
        errors.append(f"expected {expected} acceptance criteria, found {len(rows)}")
    return rows, errors


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    rows, errors = build()
    if args.json:
        print(json.dumps({"criteria": rows, "errors": errors}, ensure_ascii=False, sort_keys=True))
    else:
        print(f"criteria={len(rows)} local={sum(row['status'] == 'LOCAL' for row in rows)} external_pending={sum(row['externalPending'] is not None for row in rows)}")
        for row in rows:
            pending = f"; pending={row['externalPending']}" if row["externalPending"] else ""
            print(f"{row['criterion']}: {row['status']} via {', '.join(row['local'])}{pending}")
    if errors:
        for error in errors:
            print(f"ERROR: {error}")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
