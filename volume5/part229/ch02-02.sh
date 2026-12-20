# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 229 — Chapter 2: Adding the Setting and the Verification
# Run on: VM 230
# Script 2 of chapter 2 in this part

python3 - <<'PY'
from pathlib import Path

path = Path("/opt/ai-defense-manager/app/services/firewall_authorization_transport.py")
text = path.read_text()

old_imports = """import base64
import json
import hashlib
import re
"""
new_imports = """import base64
import json
import hashlib
import os
import re
import stat

from cryptography.exceptions import InvalidSignature
from cryptography.hazmat.primitives.asymmetric.ed25519 import Ed25519PublicKey

from app.core.config import settings
"""
if text.count(old_imports) != 1:
    raise SystemExit("Change aborted: import position is not unique")

anchor = """def _verify_token_record(
"""
helper = '''def _load_authorization_public_key():
    fd = None
    try:
        flags = os.O_RDONLY | getattr(os, "O_CLOEXEC", 0)
        flags |= getattr(os, "O_NOFOLLOW", 0)
        fd = os.open(settings.firewall_authorization_public_key_file, flags)
        metadata = os.fstat(fd)

        if not stat.S_ISREG(metadata.st_mode):
            raise ValueError("Authorization public key is not a regular file")
        if metadata.st_uid != 0:
            raise ValueError("Authorization public key owner is invalid")
        if stat.S_IMODE(metadata.st_mode) != 0o644:
            raise ValueError("Authorization public key permissions are invalid")
        if not 1 <= metadata.st_size <= 4096:
            raise ValueError("Authorization public key size is invalid")

        with os.fdopen(fd, "rb") as key_file:
            fd = None
            key_data = key_file.read(4097)

        if len(key_data) != metadata.st_size or len(key_data) > 4096:
            raise ValueError("Authorization public key size changed")

        encoded = key_data.strip()
        raw_key = base64.b64decode(encoded, validate=True)
        if len(raw_key) != 32 or base64.b64encode(raw_key) != encoded:
            raise ValueError("Authorization public key encoding is invalid")

        return Ed25519PublicKey.from_public_bytes(raw_key)
    except Exception as exc:
        raise FirewallAuthorizationTransportError(
            "Authorization public key could not be loaded"
        ) from exc
    finally:
        if fd is not None:
            os.close(fd)


'''
if text.count(anchor) != 1:
    raise SystemExit("Change aborted: insertion point for the verification function is not unique")

old_digest = """        if hashlib.sha256(canonical).hexdigest() != request_digest:
            raise ValueError("Token request digest mismatch")
    except (ValueError, TypeError, UnicodeError, RecursionError) as exc:
"""
new_digest = """        if hashlib.sha256(canonical).hexdigest() != request_digest:
            raise ValueError("Token request digest mismatch")

        public_key = _load_authorization_public_key()
        try:
            public_key.verify(
                decoded_signature,
                b"FWAUTH1\\\\n" + canonical,
            )
        except InvalidSignature as exc:
            raise ValueError("Token signature verification failed") from exc
    except (ValueError, TypeError, UnicodeError, RecursionError, OSError) as exc:
"""
if text.count(old_digest) != 1:
    raise SystemExit("Change aborted: digest check position is not unique")

updated = text.replace(old_imports, new_imports, 1)
updated = updated.replace(anchor, helper + anchor, 1)
updated = updated.replace(old_digest, new_digest, 1)
path.write_text(updated)
print("firewall_authorization_transport.py: Ed25519 verification added")
PY
