# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.4 The Password Hash
# Run on: security-core VM 220 (root)
# Script 11 of chapter 2 in this part

python3 -c 'import re,pathlib; s=pathlib.Path("/root/ai-defense-reader.hash.transcript").read_text(errors="replace"); m=re.findall(r"\$2[aby]\$\d{2}\$[./A-Za-z0-9]{53}",s); assert len(m)==1, f"Expected one bcrypt hash, found {len(m)}"; p=pathlib.Path("/root/ai-defense-reader.hash"); p.write_text(m[0]+"\n"); p.chmod(0o600); print("HASH_FILE_CREATED; FORMAT=bcrypt; LENGTH=60; MODE=600")'
