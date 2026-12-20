# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 253 — Chapter 1: Passing to the Main Code
# Run on: VM 230
# Script 1 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast
import os
import shutil
import tempfile

path = Path("app/services/firewall_inspect_evidence.py")
source = path.read_text()
original = source

def replace_once(old, new, label):
    global source
    count = source.count(old)
    if count != 1:
        raise SystemExit(f"ABORT {label}: expected 1 occurrence, found {count}")
    source = source.replace(old, new, 1)

replace_once(
    "import time\n",
    "import time\nfrom dataclasses import dataclass\n",
    "dataclass import",
)
replace_once(
    "class FirewallInspectEvidenceError(Exception):\n    pass\n\n\ndef _canonical_json(value):",
    '''class FirewallInspectEvidenceError(Exception):
    pass


@dataclass(frozen=True)
class InspectEvidenceVerifierConfig:
    key_id: str
    public_key_path: str


TEST_INSPECT_VERIFIER_CONFIG = InspectEvidenceVerifierConfig(
    key_id=EXPECTED_KEY_ID,
    public_key_path="/etc/ai-defense-manager/credentials/firewall-evidence-test-ed25519.pub",
)


def _resolve_verifier_config(verifier_config):
    if verifier_config is None:
        return InspectEvidenceVerifierConfig(
            key_id=EXPECTED_KEY_ID,
            public_key_path=settings.firewall_evidence_public_key_file,
        )
    if not isinstance(verifier_config, InspectEvidenceVerifierConfig):
        raise FirewallInspectEvidenceError("invalid_verifier_config")
    if (
        not isinstance(verifier_config.key_id, str)
        or not verifier_config.key_id
        or not isinstance(verifier_config.public_key_path, str)
        or not verifier_config.public_key_path
    ):
        raise FirewallInspectEvidenceError("invalid_verifier_config")
    return verifier_config


def _canonical_json(value):''',
    "verifier config",
)
replace_once(
    "def _load_public_key():\n    path = settings.firewall_evidence_public_key_file\n",
    "def _load_public_key(public_key_path=None):\n    path = settings.firewall_evidence_public_key_file if public_key_path is None else public_key_path\n",
    "explicit public key path",
)
replace_once(
    "    nonce,\n    now=None,\n):\n    if not isinstance(envelope, dict)",
    "    nonce,\n    now=None,\n    verifier_config=None,\n):\n    config = _resolve_verifier_config(verifier_config)\n    if not isinstance(envelope, dict)",
    "envelope config argument",
)
replace_once(
    '    if envelope["key_id"] != EXPECTED_KEY_ID:\n',
    '    if envelope["key_id"] != config.key_id:\n',
    "envelope key id",
)
replace_once(
    "    public_key = _load_public_key()\n",
    "    public_key = _load_public_key(config.public_key_path)\n",
    "load configured key",
)
replace_once(
    "    nonce,\n    now=None,\n):\n    if not isinstance(raw, bytes)",
    "    nonce,\n    now=None,\n    verifier_config=None,\n):\n    if not isinstance(raw, bytes)",
    "json config argument",
)
replace_once(
    "        nonce=nonce,\n        now=now,\n    )\n",
    "        nonce=nonce,\n        now=now,\n        verifier_config=verifier_config,\n    )\n",
    "forward config",
)

ast.parse(source)
if source == original:
    raise SystemExit("ABORT: no changes generated")

backup = path.with_name(path.name + ".bak-explicit-verifier-config")
if backup.exists():
    raise SystemExit(f"ABORT: backup already exists: {backup}")
shutil.copy2(path, backup)

fd, temporary = tempfile.mkstemp(prefix=path.name + ".", dir=str(path.parent))
try:
    with os.fdopen(fd, "w") as stream:
        stream.write(source)
        stream.flush()
        os.fsync(stream.fileno())
    os.replace(temporary, path)
except Exception:
    try:
        os.unlink(temporary)
    except FileNotFoundError:
        pass
    raise

print(f"BACKUP_CREATED {backup}")
print("VERIFIER_CONFIG_ADDED")
print("AST_PARSE_PASS")
PY
