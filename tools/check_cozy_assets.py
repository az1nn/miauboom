"""Validate the checked-in Cozy V1 PNG inventory without contacting Roblox."""
from __future__ import annotations

import argparse
import hashlib
import re
import struct
from pathlib import Path

FILES = (
    "quarto.png", "gatos.png", "acoes.png",
    "sprites/sono.png", "sprites/xixi.png", "sprites/salto.png", "sprites/laranja.png",
    "sprites/feliz.png", "sprites/dormir.png", "sprites/comida.png", "sprites/creme.png",
    "sprites/coco.png", "sprites/cinza.png", "sprites/brincar.png", "sprites/agua.png",
)
HEX64 = re.compile(r"^[0-9a-f]{64}$")


def png_size(path: Path) -> tuple[int, int]:
    with path.open("rb") as stream:
        if stream.read(8) != b"\x89PNG\r\n\x1a\n":
            raise ValueError(f"{path}: not a PNG")
        length = struct.unpack(">I", stream.read(4))[0]
        if stream.read(4) != b"IHDR" or length < 8:
            raise ValueError(f"{path}: missing IHDR")
        width, height = struct.unpack(">II", stream.read(8))
        return width, height


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--root", type=Path, default=Path(__file__).resolve().parents[1])
    args = parser.parse_args()
    root = args.root.resolve()
    assets = root / "assets" / "cozy-v1"
    catalog = (root / "src" / "shared" / "CozyCatalog.luau").read_text(encoding="utf-8")
    asset_match = re.search(r"Cozy\.assetIds\s*=\s*\{([^}]*)\}", catalog, re.S)
    allowlist_match = re.search(r"Cozy\.allowlistedAssetIds\s*=\s*\{([^}]*)\}", catalog, re.S)
    if not asset_match or not allowlist_match:
        raise SystemExit("Cozy asset ID tables are missing")
    asset_ids = dict(re.findall(r'\["([^"]+)"\]\s*=\s*(\d+)', asset_match.group(1)))
    allowlisted_ids = dict(re.findall(r'\["([^"]+)"\]\s*=\s*(\d+)', allowlist_match.group(1)))
    if asset_ids != allowlisted_ids or any(int(value) <= 0 for value in asset_ids.values()):
        raise SystemExit("Cozy asset IDs must be positive and exactly match the approved allowlist")
    for relative in FILES:
        path = assets / relative
        if not path.is_file():
            raise SystemExit(f"missing asset: {relative}")
        width, height = png_size(path)
        digest = hashlib.sha256(path.read_bytes()).hexdigest()
        pattern = re.escape(relative) + r"\"\s*\]\s*=\s*\{\s*width\s*=\s*(\d+)\s*,\s*height\s*=\s*(\d+)\s*,\s*sha256\s*=\s*\"([0-9a-f]+)\""
        match = re.search(pattern, catalog)
        if not match:
            raise SystemExit(f"missing manifest metadata: {relative}")
        if (int(match.group(1)), int(match.group(2))) != (width, height):
            raise SystemExit(f"dimension mismatch: {relative}")
        if not HEX64.fullmatch(match.group(3)) or match.group(3) != digest:
            raise SystemExit(f"sha256 mismatch: {relative}")
    if len(re.findall(r"\[\"(?:quarto|gatos|acoes|sprites/[^\"]+)\.png\"\]", catalog)) != 15:
        raise SystemExit("manifest must contain exactly 15 PNG entries")
    state = "approved IDs validated" if asset_ids else "Roblox IDs remain fallback-only"
    print(f"PASS: {len(FILES)} Cozy V1 assets, hashes and dimensions verified; {state}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
