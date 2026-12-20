# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 2: Making Tests Use Explicit Settings
# Run on: VM 230
# Script 9 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("tests/test_firewall_claim_transport.py")
source = path.read_text()

old_import = '''from app.services import firewall_claim_transport as transport
'''
new_import = '''from app.services import firewall_claim_transport as transport
from app.services import firewall_inspect_evidence as verifier
'''
assert source.count(old_import) == 1
source = source.replace(old_import, new_import, 1)

old = '''    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_timeout_is_rejected_without_retry_or_verification(self, run, verify):
'''
new = '''    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_explicit_verifier_config_is_forwarded(self, run, verify):
        run.return_value = MagicMock(
            returncode=0,
            stdout=b'{"signed":"evidence"}',
            stderr=b"",
        )
        verify.return_value = {"operation_id": OPERATION_ID}
        config = verifier.InspectEvidenceVerifierConfig(
            key_id=verifier.EXPECTED_KEY_ID,
            public_key_path="/test-only/inspect-public.pem",
        )

        result = transport.inspect_claim_record(
            valid_record(),
            verifier_config=config,
        )

        self.assertEqual(result["verified_payload"]["operation_id"], OPERATION_ID)
        self.assertIs(verify.call_args.kwargs["verifier_config"], config)

    @patch("app.services.firewall_claim_transport.verify_inspect_json")
    @patch("app.services.firewall_claim_transport.subprocess.run")
    def test_timeout_is_rejected_without_retry_or_verification(self, run, verify):
'''
assert source.count(old) == 1
updated = source.replace(old, new, 1)
ast.parse(updated)

backup = path.with_name(path.name + ".bak-explicit-verifier-forwarding")
if backup.exists():
    raise SystemExit(f"ABORT backup exists: {backup}")
shutil.copy2(path, backup)

fd, tmp = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as f:
        f.write(updated)
        f.flush()
        os.fsync(f.fileno())
    os.replace(tmp, path)
except Exception:
    try:
        os.unlink(tmp)
    except FileNotFoundError:
        pass
    raise

print(f"BACKUP_CREATED {backup}")
print("CLAIM_TRANSPORT_VERIFIER_FORWARDING_TEST_ADDED")
print("AST_PARSE_PASS")
PY
