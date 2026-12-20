# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 13 — Chapter 5: Regenerating the Password and Managing It in a File
# Section: 5.1 Why Regenerate It
# Run on: security-core VM 220 (root)
# Script 4 of chapter 5 in this part

python3 -c 'from pathlib import Path; p=Path("/root/ai-defense-reader.hash.transcript"); s=p.read_text(errors="replace"); print("PASSWORD_INPUT_PRESENT" if any(x in s.lower() for x in ("password", "enter password", "re-enter")) else "NO_PASSWORD_PROMPT_MARKER"); print("LINE_COUNT:", len(s.splitlines()))'
