#!/usr/bin/env python3
"""Record operator-supplied Roblox IDs in CozyCatalog.luau.

This helper does not upload assets or request approval. Uploading and approval
happen externally; this command only validates and records IDs supplied by the
operator.
"""

from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import stat
import sys
import tempfile
from typing import Any


SHEET_KEYS = ("quarto", "gatos", "acoes")
_ALLOWED_KEYS = frozenset(SHEET_KEYS)
_ASSIGNMENT_RE = re.compile(
    r"(?m)^[ \t]*Cozy\.(assetIds|allowlistedAssetIds)[ \t]*=[ \t]*\{"
)


class ImportError(ValueError):
    """An input or catalog validation error suitable for the CLI."""


def _json_object_pairs(pairs: list[tuple[str, Any]]) -> dict[str, Any]:
    result: dict[str, Any] = {}
    for key, value in pairs:
        if key in result:
            raise ImportError(f"duplicate JSON key: {key!r}")
        result[key] = value
    return result


def parse_ids(value: str) -> dict[str, int]:
    """Parse and validate a non-empty JSON object of sheet IDs."""
    try:
        parsed = json.loads(value, object_pairs_hook=_json_object_pairs)
    except json.JSONDecodeError as exc:
        raise ImportError(f"malformed JSON: {exc.msg}") from exc
    except ImportError:
        raise

    if not isinstance(parsed, dict):
        raise ImportError("IDs must be a JSON object")
    if not parsed:
        raise ImportError("IDs mapping must not be empty")

    unknown = sorted(set(parsed) - _ALLOWED_KEYS)
    if unknown:
        raise ImportError("unknown Cozy sheet key(s): " + ", ".join(unknown))

    result: dict[str, int] = {}
    for key, value in parsed.items():
        # bool is an int subclass, but is not a Roblox ID.
        if type(value) is not int or value <= 0:
            raise ImportError(f"ID for {key!r} must be a positive integer")
        result[key] = value

    if len(set(result.values())) != len(result):
        raise ImportError("IDs must be unique; duplicate/conflicting ID supplied")
    return result


def _find_table_end(text: str, opening: int) -> int:
    """Return the index just after a balanced Lua table, or raise."""
    depth = 0
    quote: str | None = None
    escaped = False
    i = opening
    while i < len(text):
        char = text[i]
        if quote is not None:
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == quote:
                quote = None
            i += 1
            continue
        if char in ("'", '"'):
            quote = char
            i += 1
            continue
        if char == "-" and i + 1 < len(text) and text[i + 1] == "-":
            # Skip a line comment. Lua table values emitted by this tool do
            # not contain long comments, but handling them prevents braces in
            # ordinary comments from confusing the balance check.
            end = text.find("\n", i + 2)
            i = len(text) if end < 0 else end
            continue
        if char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                return i + 1
            if depth < 0:
                break
        i += 1
    raise ImportError("malformed catalog table: unbalanced braces")


def _strip_line_comments(value: str) -> str:
    # Values in these two tables are deliberately simple. Keep quoted strings
    # intact while removing comments, so a trailing comment is accepted.
    out: list[str] = []
    quote: str | None = None
    escaped = False
    i = 0
    while i < len(value):
        char = value[i]
        if quote is not None:
            out.append(char)
            if escaped:
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == quote:
                quote = None
            i += 1
            continue
        if char in ("'", '"'):
            quote = char
            out.append(char)
            i += 1
        elif char == "-" and i + 1 < len(value) and value[i + 1] == "-":
            end = value.find("\n", i + 2)
            if end < 0:
                break
            out.append("\n")
            i = end + 1
        else:
            out.append(char)
            i += 1
    return "".join(out)


def _parse_catalog_table(table: str) -> dict[str, int]:
    """Parse one of the two restricted Cozy ID Lua tables."""
    body = _strip_line_comments(table[1:-1])
    # Both the quoted-key form emitted below and the identifier form used by
    # some hand-edited catalogs are accepted, but no other Lua expressions are.
    entry = re.compile(
        r'''\s*(?:\[\s*(["'])([A-Za-z_][A-Za-z0-9_]*)\1\s*\]|([A-Za-z_][A-Za-z0-9_]*))\s*=\s*([0-9]+)\s*(?:,|$)'''
    )
    result: dict[str, int] = {}
    position = 0
    while position < len(body):
        match = entry.match(body, position)
        if not match:
            if body[position:].strip() == "":
                break
            raise ImportError("malformed catalog table entry")
        key = match.group(2) or match.group(3)
        if key not in _ALLOWED_KEYS:
            raise ImportError(f"unknown Cozy catalog key: {key!r}")
        if key in result:
            raise ImportError(f"duplicate Cozy catalog key: {key!r}")
        result[key] = int(match.group(4))
        if result[key] <= 0:
            raise ImportError(f"catalog ID for {key!r} must be positive")
        position = match.end()
    if len(set(result.values())) != len(result):
        raise ImportError("catalog IDs must be unique; duplicate/conflicting ID")
    return result


def _catalog_tables(text: str) -> tuple[dict[str, int], dict[str, int], tuple[int, int, int, int]]:
    matches = list(_ASSIGNMENT_RE.finditer(text))
    if len(matches) != 2 or {match.group(1) for match in matches} != {
        "assetIds",
        "allowlistedAssetIds",
    }:
        raise ImportError("catalog must contain exactly one assetIds and one allowlistedAssetIds table")

    tables: dict[str, dict[str, int]] = {}
    spans: dict[str, tuple[int, int]] = {}
    for match in matches:
        start = match.end() - 1  # the opening brace matched by the regex
        end = _find_table_end(text, start)
        name = match.group(1)
        tables[name] = _parse_catalog_table(text[start:end])
        spans[name] = (match.start(), end)

    asset_ids = tables["assetIds"]
    allowlisted = tables["allowlistedAssetIds"]
    if asset_ids != allowlisted:
        raise ImportError("assetIds and allowlistedAssetIds must match exactly")
    first, second = sorted((spans["assetIds"], spans["allowlistedAssetIds"]))
    return asset_ids, allowlisted, (first[0], first[1], second[0], second[1])


def _render_table(name: str, ids: dict[str, int], newline: str) -> str:
    lines = [f"Cozy.{name} = {{{newline}"]
    for key in SHEET_KEYS:
        if key in ids:
            lines.append(f'    ["{key}"] = {ids[key]},{newline}')
    lines.append("}" )
    return "".join(lines)


def _replace_tables(text: str, ids: dict[str, int], spans: tuple[int, int, int, int]) -> str:
    first_start, first_end, second_start, second_end = spans
    newline = "\r\n" if "\r\n" in text else "\n"
    first_match = _ASSIGNMENT_RE.match(text, first_start)
    second_match = _ASSIGNMENT_RE.match(text, second_start)
    if first_match is None or second_match is None:
        raise ImportError("catalog table assignment moved while updating")
    replacements = {
        first_start: _render_table(first_match.group(1), ids, newline),
        second_start: _render_table(second_match.group(1), ids, newline),
    }
    return text[:first_start] + replacements[first_start] + text[first_end:second_start] + replacements[second_start] + text[second_end:]


def _atomic_write(path: Path, data: bytes, mode: int) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fd, temporary = tempfile.mkstemp(prefix=f".{path.name}.", dir=path.parent)
    try:
        with os.fdopen(fd, "wb") as handle:
            handle.write(data)
            handle.flush()
            os.fsync(handle.fileno())
        os.chmod(temporary, stat.S_IMODE(mode))
        os.replace(temporary, path)
    except BaseException:
        try:
            os.unlink(temporary)
        except FileNotFoundError:
            pass
        raise


def update_catalog(root: Path, ids: dict[str, int], check: bool = False) -> bool:
    """Validate and optionally update root's catalog; return whether changed."""
    path = root / "src" / "shared" / "CozyCatalog.luau"
    try:
        original = path.read_bytes()
        text = original.decode("utf-8")
    except FileNotFoundError as exc:
        raise ImportError(f"catalog not found: {path}") from exc
    except UnicodeDecodeError as exc:
        raise ImportError("catalog is not valid UTF-8") from exc

    _asset_ids, _allowlisted, spans = _catalog_tables(text)  # Validate before any write.
    updated = _replace_tables(text, ids, spans)
    data = updated.encode("utf-8")
    changed = data != original
    if changed and not check:
        _atomic_write(path, data, path.stat().st_mode)
    return changed


def _parser() -> argparse.ArgumentParser:
    root_default = Path(__file__).resolve().parents[1]
    parser = argparse.ArgumentParser(
        description=(
            "Record externally uploaded/approved Roblox IDs in CozyCatalog.luau. "
            "This tool never uploads assets or performs approval; it only records IDs supplied by the operator."
        ),
        epilog="Uploading and approval happen externally; this command only records supplied IDs.",
    )
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument(
        "--ids-json",
        "--ids-file",
        dest="ids_json",
        metavar="FILE",
        help="read the JSON object of IDs from FILE (aliases: --ids-file)",
    )
    source.add_argument("--ids", metavar="JSON", help="JSON object of sheet IDs")
    parser.add_argument("--root", type=Path, default=root_default, help="repository root (default: script's repository)")
    parser.add_argument("--check", action="store_true", help="validate without writing the catalog")
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = _parser()
    args = parser.parse_args(argv)
    try:
        if args.ids_json:
            try:
                raw = Path(args.ids_json).read_text(encoding="utf-8")
            except OSError as exc:
                raise ImportError(f"cannot read IDs JSON: {exc}") from exc
        else:
            raw = args.ids
        ids = parse_ids(raw)
        changed = update_catalog(args.root.resolve(), ids, check=args.check)
    except (ImportError, OSError) as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 2

    if args.check:
        print(f"OK: validated {len(ids)} Cozy ID(s); no files written")
    elif changed:
        print(f"Recorded {len(ids)} Cozy ID(s) in {args.root.resolve() / 'src/shared/CozyCatalog.luau'}")
    else:
        print("Already up to date; no file changes made")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
