import sys
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from check_release import evaluate  # noqa: E402

with TemporaryDirectory() as temporary:
    evidence = Path(temporary) / "external.json"
    missing = evaluate("development", evidence)
    assert missing["status"] == "DEV_READY" and "MB-012-AC8" in missing["pendingExternal"]
    assert evaluate("release", evidence)["status"] == "BLOCKED"

    evidence.write_text('{\"buildSha\":', encoding="utf-8")
    development = evaluate("development", evidence)
    assert development["status"] == "DEV_READY" and development["strictStatus"] == "NO-GO"
    assert "MB-012-AC8" in development["pendingExternal"]
    release = evaluate("release", evidence)
    assert release["status"] == "NO-GO"
    assert not any(gate["external"] and gate["status"] == "PASS" for gate in release["evidence"])

print("PASS: missing or malformed external evidence never certifies release or blocks safe development")
