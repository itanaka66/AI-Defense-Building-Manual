# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 5: Regenerating the Password and Managing It in a File
# Section: 5.2 Creating the Password and Hash
# Run on: security-core VM 220 (root)
# Script 8 of chapter 5 in this part

python3 -c 'import secrets, pathlib, os; p=pathlib.Path("/root/ai-defense-reader.password"); p.write_text(secrets.token_urlsafe(48)+"\n"); os.chmod(p,0o600); print("PASSWORD_FILE_CREATED; mode=600")'
