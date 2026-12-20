# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 248 — Chapter 1: Removing the Argument
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

changes = {
    "app/services/firewall_inspect_evidence_store.py": [
        (
            "    raw_response,\n    verified_at=None,\n):",
            "    raw_response,\n):",
            1,
        ),
        (
            "    current = int(time.time()) if verified_at is None else verified_at\n",
            "    current = int(time.time())\n",
            1,
        ),
    ],
    "tests/test_firewall_inspect_evidence_store.py": [
        (
            "        self.key_patch.start()\n",
            "        self.key_patch.start()\n"
            "        self.clock_patch = patch.object(store.time, \"time\", "
            "return_value=self.NOW + 1)\n"
            "        self.clock_patch.start()\n",
            1,
        ),
        (
            "        self.key_patch.stop()\n",
            "        self.key_patch.stop()\n"
            "        self.clock_patch.stop()\n",
            1,
        ),
        (
            "    def save(self, raw=None, verified_at=None):\n",
            "    def save(self, raw=None):\n",
            1,
        ),
        (
            "            raw_response=self.make_response() if raw is None else raw,\n"
            "            verified_at=self.NOW + 1 if verified_at is None else verified_at,\n",
            "            raw_response=self.make_response() if raw is None else raw,\n",
            1,
        ),
        (
            "        self.assertEqual(row[\"claim_id\"], self.CLAIM_ID)\n",
            "        self.assertEqual(row[\"claim_id\"], self.CLAIM_ID)\n"
            "        self.assertEqual(row[\"verified_at\"], self.NOW + 1)\n",
            1,
        ),
        (
            "        with self.assertRaises(store.FirewallInspectEvidenceStoreError):\n"
            "            self.save(verified_at=self.NOW + 30)\n",
            "        with patch.object(store.time, \"time\", return_value=self.NOW + 30):\n"
            "            with self.assertRaises(store.FirewallInspectEvidenceStoreError):\n"
            "                self.save()\n",
            1,
        ),
    ],
    "tests/test_firewall_claim_gate_e2e.py": [
        (
            "                        raw_response=raw_evidence,\n"
            "                        verified_at=evidence_now,\n",
            "                        raw_response=raw_evidence,\n",
            1,
        ),
    ],
    "tests/test_firewall_execution_claim_gate.py": [
        (
            "                raw_response=raw,\n"
            "                verified_at=now,\n",
            "                raw_response=raw,\n",
            1,
        ),
    ],
}

prepared = {}
for name, replacements in changes.items():
    path = Path(name)
    original = path.read_text()
    updated = original
    for old, new, expected in replacements:
        count = updated.count(old)
        if count != expected:
            raise SystemExit(
                f"ABORT: {name}: expected {expected} occurrences, found {count}: {old!r}"
            )
        updated = updated.replace(old, new, expected)
    ast.parse(updated, filename=name)
    prepared[name] = updated

for name in prepared:
    path = Path(name)
    backup = path.with_name(path.name + ".bak-internal-verified-at")
    if backup.exists():
        raise SystemExit(f"ABORT: backup already exists: {backup}")
    shutil.copy2(path, backup)

written = []
try:
    for name, content in prepared.items():
        path = Path(name)
        fd, temp_name = tempfile.mkstemp(
            prefix="." + path.name + ".",
            suffix=".tmp",
            dir=str(path.parent),
        )
        try:
            with os.fdopen(fd, "w") as stream:
                stream.write(content)
                stream.flush()
                os.fsync(stream.fileno())
            os.chmod(temp_name, path.stat().st_mode)
            os.replace(temp_name, path)
            written.append(name)
        finally:
            if os.path.exists(temp_name):
                os.unlink(temp_name)
except Exception:
    for name in written:
        shutil.copy2(
            Path(name).with_name(Path(name).name + ".bak-internal-verified-at"),
            name,
        )
    raise

for name in prepared:
    ast.parse(Path(name).read_text(), filename=name)

print("BACKUPS_CREATED", len(prepared))
print("AST_PARSE_PASS", len(prepared))
print("EVIDENCE_STORE_CLOCK_INTERNAL")
print("TEST_CALLERS_NO_VERIFIED_AT")
PY
