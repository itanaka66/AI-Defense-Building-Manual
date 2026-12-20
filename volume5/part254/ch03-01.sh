# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 254 — Chapter 3: The Command
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
import ast
import tempfile
from pathlib import Path

path = Path("app/cli/firewall_authorization_transport.py")
source = path.read_text()

old_import = '''from app.services.firewall_authorization_transport import (
    send_pending_authorizations,
)
'''
new_import = '''from app.services.firewall_authorization_transport import (
    TEST_SSH_CONFIG,
    TEST_VERIFIER_CONFIG,
    send_pending_authorizations,
)
'''
assert source.count(old_import) == 1
source = source.replace(old_import, new_import, 1)

old_main = '''def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--db-path", required=True, type=Path)
    parser.add_argument("--limit", type=int, default=10)
    args = parser.parse_args()
'''
new_main = '''def main(argv=None) -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--db-path", required=True, type=Path)
    parser.add_argument("--limit", type=int, default=10)
    parser.add_argument(
        "--ssh-profile",
        choices=("production", "test"),
        default="production",
    )
    args = parser.parse_args(argv)
'''
assert source.count(old_main) == 1
source = source.replace(old_main, new_main, 1)

old_call = '''            result = send_pending_authorizations(limit=args.limit, db_path=args.db_path)
'''
new_call = '''            transport_options = (
                {}
                if args.ssh_profile == "production"
                else {
                    "ssh_config": TEST_SSH_CONFIG,
                    "verifier_config": TEST_VERIFIER_CONFIG,
                }
            )
            result = send_pending_authorizations(
                limit=args.limit,
                db_path=args.db_path,
                **transport_options,
            )
'''
assert source.count(old_call) == 1
source = source.replace(old_call, new_call, 1)

ast.parse(source)
backup = path.with_name(path.name + ".bak-ssh-profile")
assert not backup.exists(), f"backup already exists: {backup}"
backup.write_text(path.read_text())
print("BACKUP_CREATED", backup)

with tempfile.NamedTemporaryFile(
    mode="w", encoding="utf-8", dir=path.parent, delete=False
) as handle:
    handle.write(source)
    temporary = Path(handle.name)

temporary.replace(path)
print("SSH_PROFILE_PRODUCTION_DEFAULT_ADDED")
print("TEST_PROFILE_USES_TEST_SSH_AND_VERIFIER_CONFIG")
print("MAIN_ACCEPTS_EXPLICIT_ARGV")
print("AST_PARSE_PASS")
PY
