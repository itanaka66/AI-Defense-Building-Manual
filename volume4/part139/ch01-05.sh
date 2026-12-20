# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 1: Checking the Differing Files
# Section: 1.1 Number of Differences
# Run on: VM 230
# Script 5 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check the size of the differences in the 17 files
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; import difflib; a=Path("/opt/ai-defense-manager/app"); b=Path("/var/tmp/ai-defense-manager-shadow/app"); files=[p.relative_to(a) for p in a.rglob("*.py") if (b/p.relative_to(a)).is_file()]; d=[r for r in files if (a/r).read_bytes()!=(b/r).read_bytes()]; [(lambda x: print(f"{r}: +{sum(1 for z in x if z.startswith(chr(43)) and not z.startswith(chr(43)*3))} -{sum(1 for z in x if z.startswith(chr(45)) and not z.startswith(chr(45)*3))}"))(list(difflib.unified_diff((a/r).read_text().splitlines(),(b/r).read_text().splitlines()))) for r in d]'
