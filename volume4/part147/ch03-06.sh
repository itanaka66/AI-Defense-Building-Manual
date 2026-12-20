# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 3: Putting It into Production
# Section: 3.2 Fixing Production
# Run on: VM 230
# Script 6 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: fix the SQL placeholders of the production audit log INSERT
# Changes: production app/services/analysis_history.py only
python3 -c 'from pathlib import Path; p=Path("/opt/ai-defense-manager/app/services/analysis_history.py"); s=p.read_text(); a="\x27analysis_run\x27, ?)\n            \x22\x22\x22,\n            (now, run_id, actor_principal_id),"; b="\x27analysis_run\x27, ?, ?)\n            \x22\x22\x22,\n            (now, run_id, actor_principal_id),"; assert s.count(a)==1, "Expected SQL placeholder line not found exactly once"; p.write_text(s.replace(a,b,1)); print("Production SQL placeholders corrected")'
