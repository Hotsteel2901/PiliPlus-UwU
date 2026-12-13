#!/usr/bin/env python3
"""Verify/apply only PiliPlus' existing Android SDK patches. No network or git reset."""
from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys
from urllib.parse import urljoin, urlsplit
from urllib.request import url2pathname

PROJECT = Path(__file__).resolve().parents[1]
SCRIPTS = PROJECT / "lib/scripts"
CONFIG = PROJECT / ".dart_tool/package_config.json"


def package_roots():
    if not CONFIG.exists():
        raise SystemExit("Run flutter pub get --enforce-lockfile first.")
    records = json.loads(CONFIG.read_text(encoding="utf-8"))["packages"]
    result = {}
    for record in records:
        if record["name"] not in {"flutter", "material_ui"}:
            continue
        url = urlsplit(urljoin(CONFIG.as_uri(), record["rootUri"]))
        if url.scheme != "file" or url.netloc:
            raise SystemExit("Expected a local SDK and package cache.")
        result[record["name"]] = Path(url2pathname(url.path)).resolve()
    sdk = result["flutter"].parents[1]
    material = result["material_ui"]
    version = json.loads((sdk / "bin/cache/flutter.version.json").read_text(encoding="utf-8"))
    if version.get("frameworkVersion") != "3.47.9" or material.name != "material_ui-1.11.0":
        raise SystemExit("Expected Flutter 3.47.9 and material_ui 1.11.0 from pubspec.lock.")
    return sdk, material


def android_patches():
    # Keep one source of truth, but never execute PowerShell or reset files.
    text = (SCRIPTS / "patch.ps1").read_text(encoding="utf-8")
    paths = dict(re.findall(r'\$(\w+)\s*=\s*"lib/scripts/([^"]+\.patch)"', text))
    for group, expected in (("patches", 26), ("patches_material", 9)):
        base = re.search(r'\$' + group + r'\s*=\s*@\(([^)]+)\)', text)
        android = re.search(r'"android"\s*\{([^}]+)\}', text[base.end():])
        names = re.findall(r'\$(\w+)', base[1])
        names += re.findall(r'\$' + group + r'\s*\+=\s*\$(\w+)', android[1])
        if len(names) != expected:
            raise SystemExit("Patch list changed. Review lib/scripts/patch.ps1.")
        patches = [(SCRIPTS / paths[name]).resolve() for name in names]
        if not all(SCRIPTS in p.parents for p in patches):
            raise SystemExit("Unexpected patch location.")
        yield patches


def git_apply(root, patch, *options):
    env = {k: v for k, v in os.environ.items() if not k.startswith('GIT_')}
    env["GIT_CEILING_DIRECTORIES"] = str(root.parent)
    return subprocess.run(
        ["git", "apply", *options, "-"],
        input=patch.read_bytes().replace(b"\r\n", b"\n"),
        cwd=root, env=env, capture_output=True, check=False,
    )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply-in", type=Path, metavar="ISOLATED_DIRECTORY",
                        help="Opt in to writing patches only inside an isolated SDK/cache directory.")
    args = parser.parse_args()
    roots = package_roots()
    if args.apply_in is not None:
        sandbox = args.apply_in.resolve()
        if sandbox == Path.home() or sandbox == Path(sandbox.anchor) or not all(
            sandbox in root.parents for root in roots
        ):
            raise SystemExit("Use an isolated directory containing BOTH the Flutter SDK and PUB_CACHE.")
    pending = []
    for root, patches in zip(roots, android_patches(), strict=True):
        applied = 0
        for patch in patches:
            if not git_apply(root, patch, "--reverse", "--check").returncode:
                applied += 1
                continue
            probe = git_apply(root, patch, "--check")
            if probe.returncode:
                sys.stderr.write(probe.stderr.decode(errors="replace"))
                raise SystemExit(f"Patch conflict, no changes made: {patch.name}")
            pending.append((root, patch))
        print(f"{root.name}: {applied}/{len(patches)} patches already present")
    if pending and args.apply_in is None:
        raise SystemExit(f"{len(pending)} SDK/cache patches missing. See docs/prism/STATUS.zh-CN.md.")
    for root, patch in pending:
        write = git_apply(root, patch)
        if write.returncode or git_apply(root, patch, "--reverse", "--check").returncode:
            raise SystemExit(f"Stopped while applying {patch.name}. Check the isolated SDK and retry.")
        print(f"Applied {patch.relative_to(SCRIPTS)}")
    print("Verified 35 Android framework/package patches.")


if __name__ == "__main__":
    main()
