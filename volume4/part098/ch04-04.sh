# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 98 — Chapter 4: Investigating the Missing Japanese Characters
# Section: 4.2 Before and After Creating the Report
# Run on: VM 230
# Script 4 of chapter 4 in this part

set -e

cd /opt/ai-defense-manager

PYTHONPATH=/opt/ai-defense-manager \
  /opt/ai-defense-manager/venv/bin/python - <<'PY'
from app.agents.security_report import SecurityReportAgent
from app.services.event_sanitizer import sanitize_analysis_text

expected = "\u30b7\u30e3\u30c9\u30a6\u74b0\u5883\u306e\u7d71\u5408\u30c6\u30b9\u30c8\u7528\u901a\u77e5\u63d0\u6848"

print("EXPECTED:", ascii(expected))
print("SANITIZER:", ascii(sanitize_analysis_text(expected, 2000)))
print("AGENT_CLEAN:", ascii(SecurityReportAgent._clean(expected, 2000)))
print("SANITIZER_MATCH:", expected == sanitize_analysis_text(expected, 2000))
print("AGENT_CLEAN_MATCH:", expected == SecurityReportAgent._clean(expected, 2000))
PY
