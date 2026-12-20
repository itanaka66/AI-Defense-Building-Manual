# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 117 — Chapter 3: File Saving in the CLI
# Section: 3.4 Path Specification
# Run on: VM 230
# Script 5 of chapter 3 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify that relative paths and parent directory references in the CLI are rejected
# Changes: none (only temporary path strings are checked)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python - <<'PY'
import importlib
from pathlib import Path

cli = importlib.import_module("app.cli.api_tokens")

cases = [
    Path("relative-token.txt"),
    Path("/root/../tmp/token.txt"),
]

for path in cases:
    try:
        cli._write_token_file("synthetic-token", path)
        rejected = False
    except ValueError:
        rejected = True

    print(f"PATH_REJECTED[{path}]:", rejected)
    assert rejected
PY
