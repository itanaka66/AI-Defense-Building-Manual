# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify that overwriting an existing token file is rejected
# Changes: create temporary files under /root only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib
import tempfile
from pathlib import Path

cli = importlib.import_module("app.cli.api_tokens")

with tempfile.TemporaryDirectory(prefix="aidm-cli-test-", dir="/root") as tmp:
    output = Path(tmp) / "existing-token.txt"
    output.write_text("original-value\n", encoding="ascii")
    output.chmod(0o600)

    rejected = False
    try:
        cli._write_token_file("replacement-value", output)
    except FileExistsError:
        rejected = True

    content = output.read_text(encoding="ascii").strip()

    print("OVERWRITE_REJECTED:", rejected)
    print("ORIGINAL_CONTENT_PRESERVED:", content == "original-value")

    assert rejected
    assert content == "original-value"
PY
