# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 147 — Chapter 3: Putting It into Production
# Section: 3.3 Running the Whole Production Test Suite
# Run on: VM 230
# Script 9 of chapter 3 in this part

# Run on: ai-defense-manager VM230
# Run as: root
# Purpose: fix the SQLite schema of the analysis history test
# Changes: tests/test_analysis_history_policy.py only
python3 -c 'from pathlib import Path; p=Path("/opt/ai-defense-manager/tests/test_analysis_history_policy.py"); s=p.read_text(); a="        self.connection.execute(\"ALTER TABLE analysis_runs ADD COLUMN actor_principal_id TEXT\")\n"; b=a+"        self.connection.execute(\"ALTER TABLE audit_logs ADD COLUMN actor_principal_id TEXT\")\n"; assert s.count(a)==1, "Expected setup line not found exactly once"; p.write_text(s.replace(a,b,1)); print("Test schema updated")'
