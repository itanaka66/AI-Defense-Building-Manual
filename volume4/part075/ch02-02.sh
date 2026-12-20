# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 75 — Chapter 2: Fixing the Mismatch in the Input Passed to the AI
# Section: 2.2 How to Fix It
# Run on: VM 230
# Script 2 of chapter 2 in this part

ROOT=/opt/ai-defense-manager

echo "===== 1. AI ANALYSIS TEST FILES ====="
find "$ROOT/tests" -maxdepth 1 -type f \
  -name '*ai_analysis*' -o -name '*log_analysis*' \
  | sort

echo
echo "===== 2. EXISTING AI PAYLOAD TESTS ====="
grep -RniE \
  '_build_event_payload|prohibited identity|agent_name|source_ip|destination_ip|sanitize_event_summary' \
  "$ROOT/tests" --include='*.py' \
  | head -200

echo
echo "===== 3. AI ANALYSIS TEST SOURCE ====="
for f in "$ROOT/tests/test_ai_analysis.py" \
         "$ROOT/tests/test_log_analysis_agent.py"; do
  if [ -f "$f" ]; then
    echo "--- $f ---"
    nl -ba "$f" | sed -n '1,300p'
  fi
done

echo
echo "===== INSPECTION COMPLETE ====="
