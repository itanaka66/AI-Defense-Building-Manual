# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 5: Regenerating the Password and Managing It in a File
# Section: 5.1 Why Regenerate It
# Run on: security-core VM 220 (root)
# Script 5 of chapter 5 in this part

python3 -c 'from pathlib import Path; s=Path("/root/ai-defense-reader.hash.transcript").read_text(errors="replace"); [(print(f"LINE {i}: length={len(x)}, bcrypt_hash={x.strip().startswith(("$2a$","$2b$","$2y$"))}")) for i,x in enumerate(s.splitlines(),1)]'
