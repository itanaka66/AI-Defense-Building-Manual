# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 114 — Chapter 1: Building the API
# Section: 1.1 The Router File
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: confirm the syntax check result of the dry-run API
# Changes: none (checks only)

cd /var/tmp/ai-defense-manager-shadow || exit 1

/opt/ai-defense-manager/venv/bin/python -m py_compile app/api/dry_runs.py
echo "PY_COMPILE_EXIT_CODE=$?"
