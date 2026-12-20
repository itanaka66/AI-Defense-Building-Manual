# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 254 — Chapter 1: Main Code
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("app/services/firewall_authorization_transport.py")
source = path.read_text()

def replace(old, new, expected, label):
    global source
    count = source.count(old)
    if count != expected:
        raise SystemExit(f"{label}: expected {expected}, found {count}")
    source = source.replace(old, new)

replace(
    "import base64\n",
    "import base64\nfrom dataclasses import dataclass\n",
    1, "dataclass import",
)

replace(
    "MAX_RESPONSE_BYTES = 4096\n",
    '''MAX_RESPONSE_BYTES = 4096


@dataclass(frozen=True)
class AuthorizationSSHTransportConfig:
    binary: str
    private_key: str
    known_hosts: str
    destination: str
    timeout_seconds: int


@dataclass(frozen=True)
class AuthorizationVerifierConfig:
    public_key_path: str
    owner_uid: int


TEST_SSH_CONFIG = AuthorizationSSHTransportConfig(
    binary="/usr/bin/ssh",
    private_key="/etc/ai-defense-manager/credentials/firewall-executor-test_ed25519",
    known_hosts="/etc/ai-defense-manager/credentials/firewall-executor-test_known_hosts",
    destination="firewall-executor-test@192.168.0.250",
    timeout_seconds=15,
)

TEST_VERIFIER_CONFIG = AuthorizationVerifierConfig(
    public_key_path="/etc/ai-defense-manager/credentials/firewall-authorization-test-ed25519.pub",
    owner_uid=999,
)
''',
    1, "configuration declarations",
)

replace(
    '''def _ssh_arguments() -> list[str]:
    return [
        SSH_BINARY,
        "-T",
        "-i", SSH_PRIVATE_KEY,
        "-o", "BatchMode=yes",
        "-o", "IdentitiesOnly=yes",
        "-o", "StrictHostKeyChecking=yes",
        "-o", f"UserKnownHostsFile={SSH_KNOWN_HOSTS}",
        "-o", "ConnectTimeout=5",
        "-o", "ClearAllForwardings=yes",
        SSH_DESTINATION,
    ]
''',
    '''def _ssh_arguments(ssh_config=None) -> list[str]:
    if ssh_config is None:
        binary = SSH_BINARY
        private_key = SSH_PRIVATE_KEY
        known_hosts = SSH_KNOWN_HOSTS
        destination = SSH_DESTINATION
    else:
        if type(ssh_config) is not AuthorizationSSHTransportConfig:
            raise FirewallAuthorizationTransportError(
                "Invalid Authorization SSH configuration"
            )
        values = (
            ssh_config.binary,
            ssh_config.private_key,
            ssh_config.known_hosts,
            ssh_config.destination,
        )
        if any(not isinstance(value, str) or not value for value in values):
            raise FirewallAuthorizationTransportError(
                "Invalid Authorization SSH configuration"
            )
        if type(ssh_config.timeout_seconds) is not int or ssh_config.timeout_seconds <= 0:
            raise FirewallAuthorizationTransportError(
                "Invalid Authorization SSH timeout"
            )
        binary, private_key, known_hosts, destination = values

    return [
        binary,
        "-T",
        "-i", private_key,
        "-o", "BatchMode=yes",
        "-o", "IdentitiesOnly=yes",
        "-o", "StrictHostKeyChecking=yes",
        "-o", f"UserKnownHostsFile={known_hosts}",
        "-o", "ConnectTimeout=5",
        "-o", "ClearAllForwardings=yes",
        destination,
    ]
''',
    1, "SSH arguments function",
)

replace(
    '''def _load_authorization_public_key():
    fd = None
    try:
        flags = os.O_RDONLY | getattr(os, "O_CLOEXEC", 0)
        flags |= getattr(os, "O_NOFOLLOW", 0)
        fd = os.open(settings.firewall_authorization_public_key_file, flags)
''',
    '''def _load_authorization_public_key(verifier_config=None):
    fd = None
    try:
        if verifier_config is None:
            key_path = settings.firewall_authorization_public_key_file
            owner_uid = 0
        else:
            if type(verifier_config) is not AuthorizationVerifierConfig:
                raise ValueError("Authorization verifier configuration is invalid")
            if (
                not isinstance(verifier_config.public_key_path, str)
                or not verifier_config.public_key_path
                or type(verifier_config.owner_uid) is not int
                or verifier_config.owner_uid < 0
            ):
                raise ValueError("Authorization verifier configuration is invalid")
            key_path = verifier_config.public_key_path
            owner_uid = verifier_config.owner_uid

        flags = os.O_RDONLY | getattr(os, "O_CLOEXEC", 0)
        flags |= getattr(os, "O_NOFOLLOW", 0)
        fd = os.open(key_path, flags)
''',
    1, "public key loader",
)

replace(
    "        if metadata.st_uid != 0:\n",
    "        if metadata.st_uid != owner_uid:\n",
    1, "public key owner validation",
)

replace(
    "    expected_jti: str | None = None,\n) -> dict:\n",
    "    expected_jti: str | None = None,\n    verifier_config=None,\n) -> dict:\n",
    1, "token verifier signature",
)

replace(
    "        public_key = _load_authorization_public_key()\n",
    "        public_key = _load_authorization_public_key(verifier_config)\n",
    1, "token verifier key loading",
)

replace(
    "def _send_record(record: dict) -> str:\n",
    "def _send_record(record: dict, *, ssh_config=None, verifier_config=None) -> str:\n",
    1, "send record signature",
)

replace(
    '''        request_digest=request_digest,
    )

    request = json.dumps(
        {"action": "authorize", "token": token},
''',
    '''        request_digest=request_digest,
        verifier_config=verifier_config,
    )

    request = json.dumps(
        {"action": "authorize", "token": token},
''',
    1, "send verifier propagation",
)

replace(
    "            _ssh_arguments(),\n",
    "            _ssh_arguments(ssh_config),\n",
    2, "send and lookup SSH arguments",
)

replace(
    "            timeout=SSH_TIMEOUT_SECONDS,\n",
    "            timeout=SSH_TIMEOUT_SECONDS if ssh_config is None else ssh_config.timeout_seconds,\n",
    2, "send and lookup SSH timeout",
)

replace(
    "def _lookup_record(record: dict) -> str:\n",
    "def _lookup_record(record: dict, *, ssh_config=None, verifier_config=None) -> str:\n",
    1, "lookup record signature",
)

replace(
    '''        expected_jti=stored_jti,
    )
''',
    '''        expected_jti=stored_jti,
        verifier_config=verifier_config,
    )
''',
    1, "lookup verifier propagation",
)

replace(
    "def send_pending_authorizations(*, limit: int = 10, db_path=None) -> dict:\n",
    "def send_pending_authorizations(*, limit: int = 10, db_path=None, ssh_config=None, verifier_config=None) -> dict:\n",
    1, "send worker signature",
)

replace(
    "            response_json = _send_record(record)\n",
    "            response_json = _send_record(\n                record, ssh_config=ssh_config, verifier_config=verifier_config\n            )\n",
    1, "send worker propagation",
)

replace(
    "def reconcile_unknown_authorizations(*, limit: int = 10, db_path=None) -> dict:\n",
    "def reconcile_unknown_authorizations(*, limit: int = 10, db_path=None, ssh_config=None, verifier_config=None) -> dict:\n",
    1, "reconcile worker signature",
)

replace(
    "            response_json = _lookup_record(record)\n",
    "            response_json = _lookup_record(\n                record, ssh_config=ssh_config, verifier_config=verifier_config\n            )\n",
    1, "reconcile worker propagation",
)

ast.parse(source)

backup = path.with_name(path.name + ".bak-explicit-auth-transport-config")
if backup.exists():
    raise SystemExit(f"Backup already exists: {backup}")

shutil.copy2(path, backup)
fd, temporary = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as handle:
        handle.write(source)
        handle.flush()
        os.fsync(handle.fileno())
    os.chmod(temporary, path.stat().st_mode)
    os.replace(temporary, path)
except Exception:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

print(f"BACKUP_CREATED {backup}")
print("AUTHORIZATION_TRANSPORT_CONFIG_ADDED")
print("SEND_LOOKUP_CONFIG_PROPAGATION_ADDED")
print("AST_PARSE_PASS")
PY
