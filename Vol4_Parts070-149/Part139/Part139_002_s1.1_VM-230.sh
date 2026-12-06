# Run on: ai-defense-manager VM
# Run as: root
# Purpose: count file differences between production and the shadow by type
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; a=Path("/opt/ai-defense-manager/app"); b=Path("/var/tmp/ai-defense-manager-shadow/app"); x={p.relative_to(a) for p in a.rglob("*") if p.is_file()}; y={p.relative_to(b) for p in b.rglob("*") if p.is_file()}; print("内容差分:",sum((a/r).read_bytes()!=(b/r).read_bytes() for r in x&y)); print("Shadowのみ:",len(y-x)); print("Productionのみ:",len(x-y))'
