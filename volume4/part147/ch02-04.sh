# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 2: Fixing the Shadow
# Section: 2.1 Fixing the Audit Log INSERT
# Run on: VM 230
# Script 4 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: fix the number of placeholders in the audit log INSERT
# Changes: shadow app/services/analysis_history.py only
python3 -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py"); s=p.read_text(); a="\x27analysis_run\x27, ?)\n            \x22\x22\x22,\n            (now, run_id, actor_principal_id),"; b="\x27analysis_run\x27, ?, ?)\n            \x22\x22\x22,\n            (now, run_id, actor_principal_id),"; assert s.count(a)==1, "Expected SQL placeholder line not found exactly once"; p.write_text(s.replace(a,b,1)); print("SQL placeholders corrected")'
