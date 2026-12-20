# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 139 — Chapter 2: Checking What to Watch for in Production
# Section: 2.1 Shadow-Only Paths
# Run on: VM 230
# Script 1 of chapter 2 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: get the list of Python source differences between production and the shadow
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; import hashlib; a=Path("/opt/ai-defense-manager/app"); b=Path("/var/tmp/ai-defense-manager-shadow/app"); x={p.relative_to(a) for p in a.rglob("*.py")}; y={p.relative_to(b) for p in b.rglob("*.py")}; print("PRODUCTION_ONLY:", *sorted(map(str,x-y)), sep="\n"); print("SHADOW_ONLY:", *sorted(map(str,y-x)), sep="\n"); print("CONTENT_DIFF:"); [print(str(r)) for r in sorted(x&y) if hashlib.sha256((a/r).read_bytes()).digest()!=hashlib.sha256((b/r).read_bytes()).digest()]'
