"""Run every check CI runs, in the same order.

Usage: uv run --frozen tools/quality.py
Requires `uv sync --frozen` to have run.

The Python side (ruff, rumdl, yamllint, yamlfix, JSON, validators, pytest) is
the pre-commit hook set over the whole tree, followed by the help freshness gate
against `origin/dev` when available.
"""

from __future__ import annotations

import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

PYTHON_STEP: tuple[Path, list[str]] = (
    ROOT,
    ["uv", "run", "--frozen", "pre-commit", "run", "--all-files", "--show-diff-on-failure"],
)
FRESHNESS_STEP: tuple[Path, list[str]] = (
    ROOT,
    [
        "uv",
        "run",
        "--frozen",
        "python",
        "tools/check_help_freshness.py",
        "--base-ref",
        "origin/dev",
        "--working-tree",
    ],
)


def _has_origin_dev() -> bool:
    """Return True when `origin/dev` shares a merge base with HEAD."""
    res = subprocess.run(
        ["git", "merge-base", "origin/dev", "HEAD"],
        cwd=ROOT,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    return res.returncode == 0


def main() -> int:
    steps: list[tuple[Path, list[str]]] = [PYTHON_STEP]
    if _has_origin_dev():
        steps.append(FRESHNESS_STEP)
    else:
        print("note: skipping help freshness check (origin/dev has no local merge base)", flush=True)

    for cwd, step in steps:
        where = "" if cwd == ROOT else f" (in {cwd.relative_to(ROOT)})"
        print(f"\n${where} {' '.join(step)}", flush=True)
        # npm is npm.cmd on Windows, which CreateProcess does not find by its bare name.
        program = shutil.which(step[0]) or step[0]
        if subprocess.run([program, *step[1:]], cwd=cwd).returncode != 0:
            print(f"quality: failed at: {' '.join(step)}", file=sys.stderr)
            return 1
    print("\nquality: all checks passed")
    return 0


if __name__ == "__main__":
    if sys.platform == "win32":
        # Piped output on Windows defaults to a legacy code page, not UTF-8.
        sys.stdout.reconfigure(encoding="utf-8", errors=getattr(sys.stdout, "errors", None) or "strict")
        sys.stderr.reconfigure(encoding="utf-8", errors=getattr(sys.stderr, "errors", None) or "strict")
    sys.exit(main())
