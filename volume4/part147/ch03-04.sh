# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 3: Putting It into Production
# Section: 3.2 Fixing Production
# Run on: VM 230
# Script 4 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: save actor_principal_id in the production audit log
# Changes: /opt/ai-defense-manager/app/services/analysis_history.py only
python3 -c 'from pathlib import Path; p=Path("/opt/ai-defense-manager/app/services/analysis_history.py"); s=p.read_text(); a="occurred_at, actor, action, target_type, target_id\n"; b="occurred_at, actor, action, target_type, target_id,\n                actor_principal_id\n"; c="            (now, run_id),\n"; d="            (now, run_id, actor_principal_id),\n"; assert s.count(a)==1 and s.count(c)==1, "Unexpected match count; file unchanged"; s=s.replace(a,b,1).replace(c,d,1); p.write_text(s); print("Production audit INSERT updated")'
