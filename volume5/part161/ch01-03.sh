# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 161 — Chapter 1: The Signing Service
# Section: 1.2 Hardening How the Private Key Is Read
# Run on: VM 230
# Script 3 of chapter 1 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/firewall_authorization_signer.py")
source = path.read_text()
source = source.replace("import re\n", "")
start = source.index("def _load_private_key() -> Ed25519PrivateKey:\n")
end = source.index("\n\ndef create_authorization_for_approved_proposal(", start)

replacement = '''def _load_private_key() -> Ed25519PrivateKey:
    path = settings.firewall_authorization_private_key_file
    fd = None

    try:
        flags = os.O_RDONLY | getattr(os, "O_CLOEXEC", 0)
        flags |= getattr(os, "O_NOFOLLOW", 0)
        fd = os.open(path, flags)
        metadata = os.fstat(fd)

        if not stat.S_ISREG(metadata.st_mode):
            raise FirewallAuthorizationSigningError(
                "Authorization private key must be a regular file"
            )
        if metadata.st_uid != EXPECTED_UID:
            raise FirewallAuthorizationSigningError(
                "Authorization private key owner is invalid"
            )
        if stat.S_IMODE(metadata.st_mode) != 0o600:
            raise FirewallAuthorizationSigningError(
                "Authorization private key permissions are invalid"
            )
        if not 1 <= metadata.st_size <= 4096:
            raise FirewallAuthorizationSigningError(
                "Authorization private key size is invalid"
            )

        with os.fdopen(fd, "rb") as key_file:
            fd = None
            key_data = key_file.read(4097)

        if len(key_data) != metadata.st_size or len(key_data) > 4096:
            raise FirewallAuthorizationSigningError(
                "Authorization private key size changed"
            )

        key = serialization.load_pem_private_key(
            key_data,
            password=None,
        )
    except FirewallAuthorizationSigningError:
        raise
    except Exception as exc:
        raise FirewallAuthorizationSigningError(
            "Authorization private key could not be loaded"
        ) from exc
    finally:
        if fd is not None:
            os.close(fd)

    if not isinstance(key, Ed25519PrivateKey):
        raise FirewallAuthorizationSigningError(
            "Authorization private key must use Ed25519"
        )

    return key
'''
path.write_text(source[:start] + replacement + source[end:])
PY
