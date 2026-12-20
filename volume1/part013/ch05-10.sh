# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 5: Regenerating the Password and Managing It in a File
# Section: 5.2 Creating the Password and Hash
# Run on: security-core VM 220 (root)
# Script 10 of chapter 5 in this part

python3 -c 'from pathlib import Path; import os,re; p=Path("/root/ai-defense-reader.new.hash"); s=p.read_text().strip(); print("FILE_EXISTS:",p.is_file()); print("MODE:",oct(p.stat().st_mode & 0o777)); print("BCRYPT_VALID:",bool(re.fullmatch(r"\$2[aby]\$\d{2}\$[./A-Za-z0-9]{53}",s)))'
