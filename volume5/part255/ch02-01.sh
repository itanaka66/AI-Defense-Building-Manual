# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 255 — Chapter 2: The Worker and inspect Paths
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import shutil

path = Path("tests/test_firewall_inspect_worker.py")
source = path.read_text()
backup = path.with_name(path.name + ".bak-explicit-ssh-config")
shutil.copy2(path, backup)

old = """        limit=10,
        verifier_config=None,
    ):
"""
new = """        limit=10,
        verifier_config=None,
        ssh_config=None,
    ):
"""
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = """                    db_path=self.db_path,
                    verifier_config=verifier_config,
                )
"""
new = """                    db_path=self.db_path,
                    ssh_config=ssh_config,
                    verifier_config=verifier_config,
                )
"""
assert source.count(old) == 2
source = source.replace(old, new)

old = """        result = self._run_worker(
                inspect_mock,
                verifier_config=config,
            )
"""
new = """        result = self._run_worker(
                inspect_mock,
                verifier_config=config,
                ssh_config=transport.TEST_SSH_CONFIG,
            )
"""
assert source.count(old) == 1
source = source.replace(old, new, 1)

old = """        self.assertIs(
            inspect_mock.call_args.kwargs["verifier_config"],
            config,
        )
        self.assertEqual(verified["nonce"], NONCE)
"""
new = """        self.assertIs(
            inspect_mock.call_args.kwargs["verifier_config"],
            config,
        )
        self.assertIs(
            inspect_mock.call_args.kwargs["ssh_config"],
            transport.TEST_SSH_CONFIG,
        )
        self.assertEqual(verified["nonce"], NONCE)
"""
assert source.count(old) == 1
source = source.replace(old, new, 1)

ast.parse(source)
temp = path.with_suffix(".py.tmp")
temp.write_text(source)
temp.replace(path)
print(f"BACKUP_CREATED {backup}")
print("WORKER_SSH_CONFIG_PROPAGATION_TEST_ADDED")
print("AST_PARSE_PASS")
PY
