# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the DB wrapper fixture DDL character by character
# Changes: none

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; s=Path("/var/tmp/ai-defense-manager-shadow/tests/test_execution_gateway.py").read_text(); start=s.index("            CREATE TABLE audit_logs (", s.index("    def test_database_wrappers_preserve_executor_principal(self):")); end=s.index("            );",start)+len("            );"); print(repr(s[start:end]))'
