# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 252 — Chapter 1: Signer
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import tempfile

target = Path("tests/test_firewall_authorization_signer.py")
source = target.read_text()

marker = "\n\nclass TestFirewallAuthorizationPrivateKeyLoading(unittest.TestCase):"
assert source.count(marker) == 2

addition = '''

    def test_explicit_db_path_uses_only_explicit_connection_and_key(self):
        test_db_path = Path("/tmp/isolated-firewall-authorization-test.db")
        test_key_path = Path("/tmp/isolated-firewall-authorization-test.pem")

        with (
            patch.object(
                signer,
                "_connection",
                side_effect=AssertionError("default database connection used"),
            ) as default_connection,
            patch.object(
                signer,
                "_connection_for_path",
                return_value=self.connection_context(),
            ) as explicit_connection,
        ):
            result = signer.create_authorization_for_approved_proposal(
                proposal_id="11111111-1111-4111-8111-111111111111",
                executor_id="test-executor",
                executor_principal_id="principal-executor",
                db_path=test_db_path,
                private_key_path=test_key_path,
            )

        default_connection.assert_not_called()
        explicit_connection.assert_called_once_with(test_db_path)
        signer._load_private_key.assert_called_with(test_key_path)
        self.assertEqual(result["status"], "pending")

    def test_missing_explicit_db_path_never_falls_back_to_default(self):
        with tempfile.TemporaryDirectory(prefix="signer-missing-db-") as directory:
            missing_db_path = Path(directory) / "missing.db"

            with (
                patch.object(
                    signer,
                    "_connection",
                    side_effect=AssertionError("default database connection used"),
                ) as default_connection,
                patch.object(
                    signer,
                    "_load_private_key",
                    return_value=self.private_key,
                ),
            ):
                with self.assertRaises(signer.FirewallAuthorizationSigningError):
                    signer.create_authorization_for_approved_proposal(
                        proposal_id="11111111-1111-4111-8111-111111111111",
                        executor_id="test-executor",
                        executor_principal_id="principal-executor",
                        db_path=missing_db_path,
                        private_key_path=Path(directory) / "test-key.pem",
                    )

            default_connection.assert_not_called()
'''

position = source.find(marker)
assert position >= 0
updated = source[:position] + addition + source[position:]
ast.parse(updated)

backup = target.with_name(target.name + ".bak-explicit-db-isolation")
assert not backup.exists(), f"Backup already exists: {backup}"
backup.write_text(source)

fd, temp_name = tempfile.mkstemp(prefix=target.name + ".", dir=str(target.parent))
try:
    with os.fdopen(fd, "w") as handle:
        handle.write(updated)
        handle.flush()
        os.fsync(handle.fileno())
    os.replace(temp_name, target)
finally:
    if os.path.exists(temp_name):
        os.unlink(temp_name)

print("BACKUP_CREATED", backup)
print("SIGNER_DB_ISOLATION_TESTS_ADDED", 2)
print("AST_PARSE_PASS")
PY
