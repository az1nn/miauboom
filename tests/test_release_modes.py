import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from check_release import public_status  # noqa: E402

assert public_status("development", "BLOCKED") == "DEV_READY"
assert public_status("development", "GO") == "GO"
assert public_status("development", "NO-GO") == "NO-GO"
assert public_status("local", "BLOCKED") == "BLOCKED"
assert public_status("release", "BLOCKED") == "BLOCKED"

print("PASS: development mode is non-blocking while release mode remains strict")
