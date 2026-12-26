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
    if not re.search(r"Cozy\.assetIds\s*=\s*\{\s*\}", catalog):
        raise SystemExit("Cozy asset IDs must remain empty until Roblox approval")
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
    print(f"PASS: {len(FILES)} Cozy V1 assets, hashes and dimensions verified; Roblox IDs remain fallback-only")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
