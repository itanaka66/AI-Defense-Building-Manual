# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 2: Fixing the Mismatch in the Input Passed to the AI
# Section: 2.1 Checking Before Running the Analysis
# Run on: VM 230
# Script 1 of chapter 2 in this part

ROOT=/opt/ai-defense-manager

echo "===== 1. AI ANALYSIS ENGINE IMPLEMENTATION ====="
nl -ba "$ROOT/app/services/ai_analysis.py" | sed -n '1,280p'

echo
echo "===== 2. AI ANALYSIS CONFIGURATION REFERENCES ====="
grep -RniE \
  'OLLAMA|OPENAI|BASE_URL|MODEL_NAME|AI_PROVIDER|AI_MODEL|analyze_events|_analyze_events_unlimited' \
  "$ROOT/app" --include='*.py' \
  | head -160

echo
echo "===== 3. ORCHESTRATOR AND AGENT CALL CHAIN ====="
nl -ba "$ROOT/app/agents/security_analysis_orchestrator.py" | sed -n '1,240p'
nl -ba "$ROOT/app/agents/threat_analysis.py" | sed -n '1,240p'

echo
echo "===== 4. ENVIRONMENT VARIABLE NAMES ONLY ====="
systemctl show ai-defense-manager.service \
  -p EnvironmentFiles --no-pager
systemctl show ai-defense-manager.service \
  -p Environment --no-pager |
  sed -E 's/=[^ ]+/=<REDACTED>/g'

echo
echo "===== INSPECTION COMPLETE ====="
