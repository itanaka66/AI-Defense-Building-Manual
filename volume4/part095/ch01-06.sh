# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 95 — Chapter 1: Examining the Running API
# Section: 1.2 Start Time and Update Times
# Run on: VM 230
# Script 6 of chapter 1 in this part

echo "===== PROCESS MODULE / FILE REFERENCES ====="
grep -E 'app/(main|agents/security_analysis_orchestrator|agents/security_report|schemas/security_analysis_response|schemas/security_report)\.py' \
  /proc/724/maps | head -30

echo
echo "===== PROCESS OPEN FILES ====="
ls -l /proc/724/fd 2>/dev/null \
  | grep -E 'ai-defense|security_report|security_analysis' \
  | head -30

echo
echo "===== PROCESS ENVIRONMENT KEYS (NAMES ONLY) ====="
tr '\0' '\n' < /proc/724/environ \
  | sed 's/=.*//' \
  | sort \
  | grep -E 'PYTHON|UVICORN|APP|ENV' || true
