# Run on: ai-defense-manager VM
# Run as: root
# Purpose: check for shadow-only paths mixed into the application code
# Changes: none (read-only)

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; root=Path("/var/tmp/ai-defense-manager-shadow/app"); terms=("/var/tmp/ai-defense-manager-shadow","ai-defense-shadow.db"); hits=[(str(p),i,line.strip()) for p in sorted(root.rglob("*.py")) for i,line in enumerate(p.read_text(encoding="utf-8").splitlines(),1) if any(t in line for t in terms)]; print("\n".join(f"{p}:{i}: {s}" for p,i,s in hits) if hits else "PASS: no Shadow-specific paths in app Python sources")'
