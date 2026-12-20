# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 11: Validating the Read Position at Startup
# Section: 11.3 The Fix
# Run on: security-core VM 220 (root)
# Script 4 of chapter 11 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/tmp/wazuh-collector-step330-test.py")
source = path.read_text(encoding="utf-8")

old_current = '''        if actual_stat.st_ino == old_inode:
            handle.seek(min(old_offset, actual_stat.st_size))
            logging.info("Resuming current alert file")
            return handle, actual_stat.st_ino
'''

new_current = '''        if actual_stat.st_ino == old_inode:
            if old_offset > actual_stat.st_size:
                raise RuntimeError(
                    "Saved offset exceeds current alert file size; "
                    "refusing unsafe resume"
                )

            handle.seek(old_offset)
            logging.info("Resuming current alert file")
            return handle, actual_stat.st_ino
'''

old_rotated = '''        handle.seek(min(old_offset, actual_stat.st_size))
        logging.info("Resuming previous rotated alert file")
'''

new_rotated = '''        if old_offset > actual_stat.st_size:
            raise RuntimeError(
                "Saved offset exceeds previous alert file size; "
                "refusing unsafe resume"
            )

        handle.seek(old_offset)
        logging.info("Resuming previous rotated alert file")
'''

if source.count(old_current) != 1:
    raise SystemExit("ABORT: current-file target is not unique")

if source.count(old_rotated) != 1:
    raise SystemExit("ABORT: rotated-file target is not unique")

updated = source.replace(old_current, new_current, 1)
updated = updated.replace(old_rotated, new_rotated, 1)

path.write_text(updated, encoding="utf-8")
print("PASS: test copy updated")
PY

echo
echo "=== MODIFIED RESUME CHECKS ==="
sed -n '355,410p' /tmp/wazuh-collector-step330-test.py

echo
echo "=== SYNTAX CHECK ==="
python3 -m py_compile /tmp/wazuh-collector-step330-test.py
