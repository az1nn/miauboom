#!/usr/bin/env python3
"""Run the same Roblox-free checks locally and in CI."""
from __future__ import annotations

import argparse
import hashlib
import io
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import tempfile
from urllib.request import urlopen
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
TOOLCHAIN = (
    ("rojo-7.5.1", "https://github.com/rojo-rbx/rojo/releases/download/v7.5.1/rojo-7.5.1-linux-x86_64.zip",
     "0d600df6c4c48a9d09c701d0c2a109c55c2db833cd9766fd7d1e6e2684843d53", ("rojo",)),
    ("luau-0.680", "https://github.com/luau-lang/luau/releases/download/0.680/luau-ubuntu.zip",
     "592487720dbd6fbfa3a9f50bdc096e410243d71bf10e515d3333a81796eda75f", ("luau", "luau-compile")),
)


def install_tools() -> dict[str, Path]:
    if platform.system() != "Linux" or platform.machine() != "x86_64":
        raise ValueError("instale Rojo 7.5.1 e Luau 0.680 e informe --tool-dir nesta plataforma")
    cache = Path(os.environ.get("XDG_CACHE_HOME", Path.home() / ".cache")) / "miauboom" / "verify"
    tools = {}
    for release, url, sha, binaries in TOOLCHAIN:
        directory = cache / release
        paths = {binary: directory / binary for binary in binaries}
        if not all(path.is_file() and os.access(path, os.X_OK) for path in paths.values()):
            print(f"[verify] Instalando {release}", flush=True)
            with urlopen(url, timeout=30) as response:
                archive = response.read()
            if hashlib.sha256(archive).hexdigest() != sha:
                raise ValueError(f"SHA-256 inesperado para {release}")
            directory.mkdir(parents=True, exist_ok=True)
            with ZipFile(io.BytesIO(archive)) as bundle:
                for binary, path in paths.items():
                    with tempfile.NamedTemporaryFile(dir=directory, delete=False) as staging:
                        temp_path = Path(staging.name)
                    try:
                        with bundle.open(binary) as source, temp_path.open("wb") as target:
                            shutil.copyfileobj(source, target)
                        temp_path.chmod(0o755)
                        temp_path.replace(path)
                    finally:
                        temp_path.unlink(missing_ok=True)
        tools.update(paths)
    return tools


def run(label: str, *command: str | Path) -> None:
    print(f"[verify] {label}", flush=True)
    subprocess.run(command, cwd=ROOT, check=True)


def verify(tools: dict[str, Path], artifact: Path) -> None:
    for script in ("check_specs", "test_publish", "check_cozy_assets", "check_criteria"):
        run(script, sys.executable, f"tools/{script}.py")
    run("Roteamento SIGA", "node", "skills/roblox/tests/validate-siga-modes.mjs")
    for test in sorted((ROOT / "tests").glob("test_*.py")):
        run(test.name, sys.executable, test)
    run("Gates de desenvolvimento", sys.executable, "tools/check_release.py", "--mode", "development")
    sources = sorted((ROOT / "src").rglob("*.luau"))
    tests = sorted((ROOT / "tests").glob("*.luau"))
    run(f"Compilação Luau ({len(sources)} fontes)", tools["luau-compile"], "--null", *sources)
    for test in tests:
        run(test.name, tools["luau"], test)
    artifact.parent.mkdir(parents=True, exist_ok=True)
    run("Build Rojo", tools["rojo"], "build", "--output", artifact)
    if not artifact.is_file() or artifact.stat().st_size == 0:
        raise ValueError("Rojo não produziu o artefato")
    print(f"[verify] OK — {len(tests)} testes Luau e build Rojo", flush=True)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--artifact", type=Path, help="destino opcional .rbxlx fora do artefato da raiz")
    parser.add_argument("--tool-dir", type=Path, help="diretório com Rojo 7.5.1, Luau e luau-compile 0.680")
    args = parser.parse_args()
    artifact = args.artifact.resolve() if args.artifact else None
    if artifact and (artifact.suffix != ".rbxlx" or artifact == (ROOT / "MiauBoom.rbxlx").resolve()):
        parser.error("use um destino .rbxlx diferente de MiauBoom.rbxlx na raiz")
    try:
        tools = ({name: (args.tool_dir / name).resolve() for name in ("rojo", "luau", "luau-compile")}
                 if args.tool_dir else install_tools())
        with tempfile.TemporaryDirectory(prefix="miauboom-verify-") as tmp:
            verify(tools, artifact or Path(tmp) / "MiauBoom.rbxlx")
    except (OSError, ValueError, subprocess.CalledProcessError) as error:
        print(f"[verify] FALHA: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
