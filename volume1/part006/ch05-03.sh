# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 5: Searching the Per-Day Directories Recursively
# Section: 5.3 Unit Tests
# Run on: security-core VM 220 (root)
# Script 3 of chapter 5 in this part

/usr/bin/python3 - <<'PY'
import importlib.util
import tempfile
import gzip
import os
from pathlib import Path

candidate = "/tmp/wazuh-collector-rotation-test.py"

spec = importlib.util.spec_from_file_location(
    "collector_rotation_test", candidate
)
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)

with tempfile.TemporaryDirectory() as tmp:
    root = Path(tmp)
    nested = root / "2026" / "Nov"
    nested.mkdir(parents=True)

    old_json = nested / "ossec-alerts-18.json"
    old_json.write_text('{"id":"test-001"}\n')

    archive = nested / "ossec-alerts-17.json.gz"
    with gzip.open(archive, "wt") as f:
        f.write('{"id":"test-archive"}\n')

    module.ALERT_DIR = root

    # TEST 1: recursive discovery
    found = module.find_inode_file(old_json.stat().st_ino)
    assert found == old_json, f"Unexpected path: {found}"
    print("PASS: recursive JSON inode discovery")

    # TEST 2: compressed archive exclusion
    found_archive = module.find_inode_file(archive.stat().st_ino)
    assert found_archive is None, f"Archive unexpectedly found: {found_archive}"
    print("PASS: compressed archive excluded")

    # TEST 3: permission/traversal errors fail closed
    original_scandir = module.os.scandir

    def blocked_scandir(path):
        if Path(path) == root / "2026":
            raise PermissionError("simulated permission denial")
        return original_scandir(path)

    module.os.scandir = blocked_scandir
    try:
        try:
            module.find_inode_file(old_json.stat().st_ino)
        except PermissionError:
            print("PASS: traversal error propagated (fail closed)")
        else:
            raise AssertionError("Traversal error was silently ignored")
    finally:
        module.os.scandir = original_scandir

print("PASS: all recursive inode search tests")
PY
