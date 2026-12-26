#!/usr/bin/env python3
"""Deterministic offline tests for tools/import_cozy_ids.py."""

from __future__ import annotations

import json
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
TOOL = ROOT / "tools" / "import_cozy_ids.py"
CATALOG = ROOT / "src" / "shared" / "CozyCatalog.luau"


class CozyImportTests(unittest.TestCase):
    def run_tool(self, root: Path, *args: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [sys.executable, str(TOOL), "--root", str(root), *args],
            cwd=ROOT,
            text=True,
            capture_output=True,
            check=False,
        )

    def make_root(self) -> tuple[tempfile.TemporaryDirectory[str], Path]:
        temporary = tempfile.TemporaryDirectory()
        root = Path(temporary.name)
        destination = root / "src" / "shared"
        destination.mkdir(parents=True)
        shutil.copyfile(CATALOG, destination / "CozyCatalog.luau")
        return temporary, root

    def test_help_and_check_do_not_write_real_catalog(self) -> None:
        before = CATALOG.read_bytes()
        result = subprocess.run(
            [sys.executable, str(TOOL), "--help"],
            cwd=ROOT,
            text=True,
            capture_output=True,
            check=False,
        )
        self.assertEqual(result.returncode, 0)
        self.assertIn("Uploading and approval happen externally", result.stdout)

        temporary, root = self.make_root()
        try:
            catalog = root / "src" / "shared" / "CozyCatalog.luau"
            original = catalog.read_bytes()
            result = self.run_tool(root, "--check", "--ids", '{"quarto": 101, "gatos": 202, "acoes": 303}')
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(catalog.read_bytes(), original)
            self.assertEqual(CATALOG.read_bytes(), before)
        finally:
            temporary.cleanup()

    def test_write_is_idempotent_and_accepts_ids_file_alias(self) -> None:
        temporary, root = self.make_root()
        try:
            ids_file = root / "ids.json"
            ids_file.write_text(json.dumps({"acoes": 303, "quarto": 101, "gatos": 202}), encoding="utf-8")
            catalog = root / "src" / "shared" / "CozyCatalog.luau"
            result = self.run_tool(root, "--ids-file", str(ids_file))
            self.assertEqual(result.returncode, 0, result.stderr)
            written = catalog.read_bytes()
            text = written.decode("utf-8")
            self.assertIn('["quarto"] = 101', text)
            self.assertIn('["gatos"] = 202', text)
            self.assertIn('["acoes"] = 303', text)
            self.assertEqual(text.count('["quarto"] = 101'), 2)
            self.assertEqual(text.count('["gatos"] = 202'), 2)
            self.assertEqual(text.count('["acoes"] = 303'), 2)

            result = self.run_tool(root, "--ids", '{"quarto": 101, "gatos": 202, "acoes": 303}')
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(catalog.read_bytes(), written)
        finally:
            temporary.cleanup()

    def test_invalid_inputs_are_refused_without_writing(self) -> None:
        invalid_values = (
            "{}",
            '{"unknown": 1}',
            '{"quarto": 0}',
            '{"quarto": -1}',
            '{"quarto": 1.5}',
            '{"quarto": true}',
            '{"quarto": 1, "gatos": 1}',
            '{"quarto": 1, "quarto": 2}',
            "not-json",
        )
        temporary, root = self.make_root()
        try:
            catalog = root / "src" / "shared" / "CozyCatalog.luau"
            original = catalog.read_bytes()
            for value in invalid_values:
                with self.subTest(value=value):
                    result = self.run_tool(root, "--ids", value)
                    self.assertNotEqual(result.returncode, 0)
                    self.assertEqual(catalog.read_bytes(), original)

            malformed = original.decode("utf-8").replace("Cozy.assetIds = {}", "Cozy.assetIds = { nope }")
            catalog.write_text(malformed, encoding="utf-8")
            malformed_before = catalog.read_bytes()
            result = self.run_tool(root, "--ids", '{"quarto": 1}')
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(catalog.read_bytes(), malformed_before)
        finally:
            temporary.cleanup()


if __name__ == "__main__":
    unittest.main()
