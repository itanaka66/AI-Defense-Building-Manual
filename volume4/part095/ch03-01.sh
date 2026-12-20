# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 3: Checks Before Putting It into Production
# Section: 3.1 File Permissions and Import
# Run on: VM 230
# Script 1 of chapter 3 in this part

cd /opt/ai-defense-manager

echo "===== FIFTH AGENT FILES ====="
for f in \
  app/agents/security_report.py \
  app/schemas/security_report.py \
  app/agents/security_analysis_orchestrator.py \
  app/schemas/security_analysis_response.py \
  tests/test_security_report_agent.py
do
  stat -c '%A %a %U:%G %s %y %n' "$f"
  namei -l "$f" | tail -n 6
  echo
done

echo "===== SERVICE USER READ ACCESS ====="
runuser -u ai-defense -- test -r app/agents/security_report.py \
  && echo "security_report.py: READABLE" \
  || echo "security_report.py: NOT_READABLE"

runuser -u ai-defense -- test -r app/schemas/security_report.py \
  && echo "security_report schema: READABLE" \
  || echo "security_report schema: NOT_READABLE"

runuser -u ai-defense -- test -r app/agents/security_analysis_orchestrator.py \
  && echo "orchestrator: READABLE" \
  || echo "orchestrator: NOT_READABLE"

runuser -u ai-defense -- test -r app/schemas/security_analysis_response.py \
  && echo "response schema: READABLE" \
  || echo "response schema: NOT_READABLE"
