import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from check_external_evidence import validate  # noqa: E402


sha = "a" * 40
valid = {
    "schemaVersion": 1,
    "environment": "studio-private",
    "buildSha": sha,
    "recordedAt": "2026-12-25T00:00:00Z",
    "gates": {
        "MB-012-AC2": {
            "status": "PASS",
            "source": "Studio",
            "environment": "Windows Studio",
            "recordedAt": "2026-12-25T00:00:00Z",
            "checks": {
                "criticalJourney": True, "reconnectDuringChoose": True,
                "realDataStore": True, "noProductionData": True,
            },
            "artifacts": ["docs/external-evidence.md"],
        }
    },
}
evidence, errors = validate(valid, sha)
assert not errors and evidence["MB-012-AC2"]["status"] == "PASS"

blocked = {
    **valid,
    "gates": {
        "MB-012-AC2": {
            "status": "BLOCKED",
            "source": "local",
            "environment": "WSL",
            "recordedAt": "2026-12-25T00:00:00Z",
            "reason": "Studio unavailable",
        }
    },
}
_, errors = validate(blocked, sha)
assert not errors

invalid = {**valid, "buildSha": "b" * 40}
_, errors = validate(invalid, sha)
assert errors and "buildSha does not match HEAD" in errors[0]

invalid = {**valid, "gates": {"MB-012-AC2": {"status": "PASS", "source": "fake"}}}
_, errors = validate(invalid, sha)
assert errors

item = valid["gates"]["MB-012-AC2"]
_, errors = validate({**valid, "gates": {"MB-012-AC2": {**item, "checks": {"unrelated": True}}}}, sha)
assert any("realDataStore" in error and "reconnectDuringChoose" in error for error in errors)

print("PASS: external evidence schema, SHA binding, required PASS checks and artifacts, BLOCKED reasons")
