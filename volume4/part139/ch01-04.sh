# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 1: Checking the Differing Files
# Section: 1.1 Number of Differences
# Run on: VM 230
# Script 4 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the number of substantive Python source differences
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; a=Path("/opt/ai-defense-manager/app"); b=Path("/var/tmp/ai-defense-manager-shadow/app"); files=[p.relative_to(a) for p in a.rglob("*.py") if (b/p.relative_to(a)).is_file()]; d=[r for r in files if (a/r).read_bytes()!=(b/r).read_bytes()]; print("Python source differences:",len(d)); [print(r) for r in d]'
