# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 243 — Chapter 1: Rejection Tests
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && python3 - <<'PY'
import ast
import shutil
import tempfile
from pathlib import Path

path = Path("tests/test_firewall_inspect_evidence.py")
source = path.read_text()
anchor = "    def test_rejects_duplicate_json_keys(self):\n"

if source.count(anchor) != 1:
    raise SystemExit("PATCH_ABORT: insertion_anchor_count_not_one")

lines = [
    "    def test_rejects_tampered_signature(self):",
    "        import json",
    "        response = json.loads(self.make_response())",
    "        signature = bytearray(base64.b64decode(response['evidence']['signature']))",
    "        signature[0] ^= 1",
    "        response['evidence']['signature'] = base64.b64encode(signature).decode('ascii')",
    "        raw = json.dumps(response).encode('utf-8')",
    "        with self.assertRaises(verifier.FirewallInspectEvidenceError) as ctx:",
    "            self.verify(raw)",
    "        self.assertEqual(str(ctx.exception), 'signature_verification_failed')",
    "",
    "    def test_rejects_request_digest_mismatch(self):",
    "        with self.assertRaises(verifier.FirewallInspectEvidenceError) as ctx:",
    "            self.verify(request_digest='c' * 64)",
    "        self.assertEqual(str(ctx.exception), 'request_binding_mismatch')",
    "",
    "    def test_rejects_evidence_from_future(self):",
    "        payload = self.make_payload()",
    "        payload['issued_at'] = self.now + verifier.MAX_FUTURE_SKEW_SECONDS + 1",
    "        with self.assertRaises(verifier.FirewallInspectEvidenceError) as ctx:",
    "            self.verify(self.make_response(payload))",
    "        self.assertEqual(str(ctx.exception), 'evidence_from_future')",
    "",
    "    def test_rejects_outer_response_mutation_flag(self):",
    "        import json",
    "        response = json.loads(self.make_response())",
    "        response['mutated'] = True",
    "        raw = json.dumps(response).encode('utf-8')",
    "        with self.assertRaises(verifier.FirewallInspectEvidenceError) as ctx:",
    "            self.verify(raw)",
    "        self.assertEqual(str(ctx.exception), 'inspect_reports_mutation')",
    "",
]

updated = source.replace(anchor, "\n".join(lines) + "\n" + anchor)
ast.parse(updated)
compile(updated, str(path), "exec")

backup = path.with_suffix(path.suffix + ".bak")
if backup.exists():
    raise SystemExit("PATCH_ABORT: backup_already_exists")
shutil.copy2(path, backup)

with tempfile.NamedTemporaryFile(
    mode="w", encoding="utf-8", dir=path.parent, delete=False
) as tmp:
    tmp.write(updated)
    temp_path = Path(tmp.name)

temp_path.replace(path)
print("PATCH_PASS")
print("BACKUP=", backup)
print("AST_PARSE_PASS")
print("COMPILE_PASS")
print("ADDED_TESTS=4")
PY
