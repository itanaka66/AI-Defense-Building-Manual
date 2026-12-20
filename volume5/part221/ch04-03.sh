# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 221 — Chapter 4: Loading the Private Key Safely
# Run on: LXC401
# Script 3 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path
p = Path("/usr/local/libexec/firewall-executor-test/firewall_inspect_signing.py")
s = p.read_text()
s = s.replace("import json\n", "import json\nimport os\nimport stat\n\nfrom cryptography.hazmat.primitives import serialization\n")
anchor = "\n\ndef create_envelope(payload, private_key, key_id):\n"
addition = '''

def load_private_key(path):
    try:
        fd = os.open(path, os.O_RDONLY | getattr(os, "O_NOFOLLOW", 0))
        try:
            info = os.fstat(fd)
            if not stat.S_ISREG(info.st_mode) or info.st_uid != 0 or stat.S_IMODE(info.st_mode) != 0o600:
                raise InspectSignatureError("unsafe_private_key_file")
            with os.fdopen(fd, "rb", closefd=False) as stream:
                data = stream.read(16385)
            if not data or len(data) > 16384:
                raise InspectSignatureError("invalid_private_key_file")
        finally:
            os.close(fd)
        key = serialization.load_pem_private_key(data, password=None)
        if not isinstance(key, Ed25519PrivateKey):
            raise InspectSignatureError("invalid_signing_key")
        return key
    except InspectSignatureError:
        raise
    except Exception as exc:
        raise InspectSignatureError("private_key_load_failed") from exc
'''
if s.count(anchor) != 1:
    raise SystemExit("ABORT: insertion point mismatch")
s = s.replace(anchor, addition + anchor)
p.write_text(s)
PY
