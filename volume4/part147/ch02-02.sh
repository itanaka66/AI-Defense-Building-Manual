# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 2: Fixing the Shadow
# Section: 2.1 Fixing the Audit Log INSERT
# Run on: VM 230
# Script 2 of chapter 2 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: add the principal ID to the shadow audit log INSERT
# Changes: shadow app/services/analysis_history.py only
python3 -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/app/services/analysis_history.py"); s=p.read_text(); a="occurred_at, actor, action, target_type, target_id\n"; b="occurred_at, actor, action, target_type, target_id,\n                actor_principal_id\n"; c="            (now, run_id),\n"; d="            (now, run_id, actor_principal_id),\n"; assert s.count(a)==1 and s.count(c)==1, "Unexpected match count; file unchanged"; s=s.replace(a,b,1).replace(c,d,1); p.write_text(s); print("Shadow audit INSERT updated")'
