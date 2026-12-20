# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 104 — Chapter 3: Retrieving the Principal ID in Authentication
# Section: 3.1 authenticate_token()
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Target: shadow app/services/api_tokens.py only
# Purpose: add an authentication function that returns principal information, keeping the existing verify_token compatible
# Changes: 1 shadow source file. No DB schema or data changes

set -e
cd /var/tmp/ai-defense-manager-shadow

cp -a app/services/api_tokens.py \
  app/services/api_tokens.py.pre-authenticate-principal

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/api_tokens.py")
source = path.read_text()

start = source.index("def verify_token(")
old = source[start:]

new = '''def authenticate_token(
    plaintext_token: str,
    required_scope: str,
) -> dict[str, str] | None:
    """Validate a token and return its authenticated identity."""

    if required_scope not in ALLOWED_SCOPES:
        return None

    if not isinstance(plaintext_token, str) or len(plaintext_token) > 512:
        hmac.compare_digest(DUMMY_HASH, DUMMY_HASH)
        return None

    token_id, separator, secret = plaintext_token.partition(".")

    if (
        not separator
        or not TOKEN_ID_PATTERN.fullmatch(token_id)
        or not secret
        or len(secret) > 256
    ):
        supplied_hash = hashlib.sha256(b"malformed-token").hexdigest()
        hmac.compare_digest(DUMMY_HASH, supplied_hash)
        return None

    supplied_hash = hashlib.sha256(secret.encode("utf-8")).hexdigest()

    with _connect() as conn:
        row = conn.execute(
            """
            SELECT secret_hash, scopes, expires_at, revoked_at, principal_id
            FROM api_tokens
            WHERE token_id = ?
            """,
            (token_id,),
        ).fetchone()

        expected_hash = row["secret_hash"] if row else DUMMY_HASH
        hash_matches = hmac.compare_digest(expected_hash, supplied_hash)

        if not row or not hash_matches or row["revoked_at"] is not None:
            return None

        try:
            expiry = datetime.fromisoformat(row["expires_at"])
            scopes = json.loads(row["scopes"])
        except (ValueError, TypeError):
            return None

        if expiry.tzinfo is None or datetime.now(timezone.utc) >= expiry:
            return None

        if (
            not isinstance(scopes, list)
            or not all(
                isinstance(scope, str) and scope in ALLOWED_SCOPES
                for scope in scopes
            )
        ):
            return None

        if required_scope not in scopes:
            raise PermissionError("Insufficient API token scope")

        principal_id = _validate_principal_id(row["principal_id"])
        if principal_id is None:
            return None

        conn.execute(
            "UPDATE api_tokens SET last_used_at = ? WHERE token_id = ?",
            (datetime.now(timezone.utc).isoformat(), token_id),
        )

    return {
        "token_id": token_id,
        "principal_id": principal_id,
    }


def verify_token(plaintext_token: str, required_scope: str) -> bool:
    """Preserve the legacy boolean token-validation contract."""

    if required_scope not in ALLOWED_SCOPES:
        return False

    if not isinstance(plaintext_token, str) or len(plaintext_token) > 512:
        hmac.compare_digest(DUMMY_HASH, DUMMY_HASH)
        return False

    token_id, separator, secret = plaintext_token.partition(".")

    if (
        not separator
        or not TOKEN_ID_PATTERN.fullmatch(token_id)
        or not secret
        or len(secret) > 256
    ):
        supplied_hash = hashlib.sha256(b"malformed-token").hexdigest()
        hmac.compare_digest(DUMMY_HASH, supplied_hash)
        return False

    supplied_hash = hashlib.sha256(secret.encode("utf-8")).hexdigest()

    with _connect() as conn:
        row = conn.execute(
            """
            SELECT secret_hash, scopes, expires_at, revoked_at
            FROM api_tokens
            WHERE token_id = ?
            """,
            (token_id,),
        ).fetchone()

        expected_hash = row["secret_hash"] if row else DUMMY_HASH
        hash_matches = hmac.compare_digest(expected_hash, supplied_hash)

        if not row or not hash_matches or row["revoked_at"] is not None:
            return False

        try:
            expiry = datetime.fromisoformat(row["expires_at"])
            scopes = json.loads(row["scopes"])
        except (ValueError, TypeError):
            return False

        if expiry.tzinfo is None or datetime.now(timezone.utc) >= expiry:
            return False

        if (
            not isinstance(scopes, list)
            or not all(
                isinstance(scope, str) and scope in ALLOWED_SCOPES
                for scope in scopes
            )
        ):
            return False

        if required_scope not in scopes:
            raise PermissionError("Insufficient API token scope")

        conn.execute(
            "UPDATE api_tokens SET last_used_at = ? WHERE token_id = ?",
            (datetime.now(timezone.utc).isoformat(), token_id),
        )

    return True
'''

if not old.startswith("def verify_token("):
    raise SystemExit("VERIFY_TOKEN_START_MISMATCH")

path.write_text(source[:start] + new)
print("AUTHENTICATE_TOKEN_ADDED")
PY

/opt/ai-defense-manager/venv/bin/python -m py_compile \
  app/services/api_tokens.py

echo "SYNTAX_CHECK=PASS"
