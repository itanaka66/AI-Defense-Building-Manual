# Run on: ai-defense-manager VM
# Run as: root
# Purpose: verify the shadow change difference and Python syntax
# Changes: none

diff -u /var/tmp/ai-defense-manager-shadow/app/main.py.pre-dynamic-body-limit-message /var/tmp/ai-defense-manager-shadow/app/main.py
/opt/ai-defense-manager/venv/bin/python -c 'import ast; from pathlib import Path; ast.parse(Path("/var/tmp/ai-defense-manager-shadow/app/main.py").read_text()); print("Python syntax OK")'
