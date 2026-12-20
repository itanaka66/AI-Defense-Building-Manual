# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 252 — Chapter 2: SSH Profiles for Claim Sending
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os

path = Path("app/services/firewall_claim_transport.py")
source = path.read_text()
assert "from dataclasses import dataclass" not in source
assert "class SSHTransportConfig" not in source
assert "MAX_RESPONSE_BYTES = 4096\nLEASE_SECONDS = 30\n" in source

updated = source.replace(
    "import time\nfrom datetime import datetime, timezone\n",
    "import time\nfrom dataclasses import dataclass\nfrom datetime import datetime, timezone\n",
    1,
)
marker = "MAX_RESPONSE_BYTES = 4096\nLEASE_SECONDS = 30\n"
addition = '''MAX_RESPONSE_BYTES = 4096
LEASE_SECONDS = 30


@dataclass(frozen=True)
class SSHTransportConfig:
    binary: str
    private_key: str
    known_hosts: str
    destination: str
    timeout_seconds: int


TEST_SSH_CONFIG = SSHTransportConfig(
    binary="/usr/bin/ssh",
    private_key="/etc/ai-defense-manager/credentials/firewall-executor-test_ed25519",
    known_hosts="/etc/ai-defense-manager/credentials/firewall-executor-test_known_hosts",
    destination="firewall-executor-test@192.168.0.250",
    timeout_seconds=15,
)


def _ssh_arguments_for_config(config):
    if not isinstance(config, SSHTransportConfig):
        raise FirewallClaimTransportError("SSH transport configuration is invalid")
    return [
        config.binary,
        "-T",
        "-i", config.private_key,
        "-o", "BatchMode=yes",
        "-o", "IdentitiesOnly=yes",
        "-o", "StrictHostKeyChecking=yes",
        "-o", f"UserKnownHostsFile={config.known_hosts}",
        "-o", "ConnectTimeout=5",
        "-o", "ClearAllForwardings=yes",
        config.destination,
    ]
'''
updated = updated.replace(marker, addition, 1)

ast.parse(updated)
backup = path.with_name(path.name + ".bak-ssh-profile-definition")
assert not backup.exists()
backup.write_text(source)
temp = path.with_name(path.name + ".tmp")
temp.write_text(updated)
os.replace(temp, path)
ast.parse(path.read_text())
print("BACKUP_CREATED", backup.name)
print("SSH_PROFILE_DEFINITION_ADDED")
print("AST_PARSE_PASS")
PY
