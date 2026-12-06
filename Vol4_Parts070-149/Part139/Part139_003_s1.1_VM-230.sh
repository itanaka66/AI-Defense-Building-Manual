# Run on: ai-defense-manager VM
# Run as: root
# Purpose: count the 33 content-differing files by directory
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; from collections import Counter; a=Path("/opt/ai-defense-manager/app"); b=Path("/var/tmp/ai-defense-manager-shadow/app"); x={p.relative_to(a) for p in a.rglob("*") if p.is_file()}; y={p.relative_to(b) for p in b.rglob("*") if p.is_file()}; c=Counter(str(r.parent) for r in x&y if (a/r).read_bytes()!=(b/r).read_bytes()); [print(f"{k}: {v}") for k,v in sorted(c.items())]'
