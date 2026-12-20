# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 2: Preparing the Definition Files
# Section: 2.4 The Password Hash
# Run on: security-core VM 220 (root)
# Script 10 of chapter 2 in this part

python3 -c 'import re,pathlib; p=pathlib.Path("/root/ai-defense-reader.hash.transcript"); s=p.read_text(errors="replace") if p.exists() else ""; m=re.findall(r"\$(?:2[aby]|argon2id)\$[^\s\x1b]+",s); print("TRANSCRIPT_EXISTS:",p.exists()); print("HASH_COUNT:",len(m)); print("HASH_LENGTH:",len(m[-1]) if m else 0); print("RESULT:", "HASH_FOUND" if m else "HASH_NOT_FOUND")'
