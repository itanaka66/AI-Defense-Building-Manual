# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 1: Checking the Differing Files
# Section: 1.3 Syntax and All Tests
# Run on: VM 230
# Script 12 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: syntax check of all shadow Python source
# Changes: none (checked in memory; no files written)

runuser -u ai-defense -- sh -c 'cd /var/tmp/ai-defense-manager-shadow && /opt/ai-defense-manager/venv/bin/python -c '\''import pathlib; files=sorted(pathlib.Path("app").rglob("*.py")); [compile(p.read_text(encoding="utf-8"), str(p), "exec") for p in files]; print(f"Syntax OK: {len(files)} Python files")'\'''
