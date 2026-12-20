# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 117 — Chapter 3: File Saving in the CLI
# Section: 3.1 Saving and Permissions
# Run on: VM 230
# Script 1 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify normal saving and 0600 permissions in a root-only directory
# Changes: create temporary files under /root only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib
import stat
import tempfile
from pathlib import Path

cli = importlib.import_module("app.cli.api_tokens")

with tempfile.TemporaryDirectory(prefix="aidm-cli-test-", dir="/root") as tmp:
    output = Path(tmp) / "token.txt"
    cli._write_token_file("synthetic-token-value", output)

    info = output.stat()
    content = output.read_text(encoding="ascii").strip()

    print("FILE_CREATED:", output.is_file())
    print("CONTENT_MATCH:", content == "synthetic-token-value")
    print("FILE_MODE:", oct(stat.S_IMODE(info.st_mode)))
    print("FILE_OWNER_IS_ROOT:", info.st_uid == 0)

    assert content == "synthetic-token-value"
    assert stat.S_IMODE(info.st_mode) == 0o600
    assert info.st_uid == 0
PY
