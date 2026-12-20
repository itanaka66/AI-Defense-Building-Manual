# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 117 — Chapter 3: File Saving in the CLI
# Section: 3.2 Overwriting and Symbolic Links
# Run on: VM 230
# Script 3 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify that writing a token through a symbolic link is rejected
# Changes: create temporary files and links under /root only

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib
import tempfile
from pathlib import Path

cli = importlib.import_module("app.cli.api_tokens")

with tempfile.TemporaryDirectory(prefix="aidm-cli-test-", dir="/root") as tmp:
    base = Path(tmp)
    target = base / "target.txt"
    link = base / "token-link.txt"

    target.write_text("protected-value\n", encoding="ascii")
    target.chmod(0o600)
    link.symlink_to(target)

    rejected = False
    try:
        cli._write_token_file("attacker-value", link)
    except (FileExistsError, OSError):
        rejected = True

    target_content = target.read_text(encoding="ascii").strip()

    print("SYMLINK_WRITE_REJECTED:", rejected)
    print("TARGET_CONTENT_PRESERVED:", target_content == "protected-value")
    print("LINK_STILL_SYMLINK:", link.is_symlink())

    assert rejected
    assert target_content == "protected-value"
    assert link.is_symlink()
PY
