# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 5: Searching the Per-Day Directories Recursively
# Section: 5.2 A Function That Searches Recursively
# Run on: security-core VM 220 (root)
# Script 2 of chapter 5 in this part

set -e

TEST=/tmp/wazuh-collector-rotation-test.py

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-rotation-test.py")
source = path.read_text()

start = source.index("def find_inode_file(inode):")
end = source.index("\n\ndef open_initial_file(state):", start)

replacement = '''def find_inode_file(inode):
    """
    Recursively locate a previous uncompressed JSON alert file.

    Directory traversal errors are propagated. Returning None is allowed
    only after the entire accessible alert tree has been searched.
    Compressed archives are deliberately excluded.
    """
    pending = [ALERT_DIR]

    while pending:
        directory = pending.pop()

        with os.scandir(directory) as entries:
            for entry in entries:
                if entry.is_dir(follow_symlinks=False):
                    pending.append(Path(entry.path))
                    continue

                if not entry.is_file(follow_symlinks=False):
                    continue

                if not entry.name.endswith(".json"):
                    continue

                if entry.inode() == inode:
                    return Path(entry.path)

    return None
'''

updated = source[:start] + replacement + source[end:]
path.write_text(updated)
PY

echo "=== SYNTAX VALIDATION ==="
/usr/bin/python3 -m py_compile "$TEST"

echo
echo "=== CANDIDATE FUNCTION ==="
sed -n '310,375p' "$TEST"

echo
echo "=== PRODUCTION HASH (MUST REMAIN UNCHANGED) ==="
sha256sum /usr/local/lib/wazuh-collector/collector.py

echo
echo "=== TEST COPY HASH ==="
sha256sum "$TEST"
