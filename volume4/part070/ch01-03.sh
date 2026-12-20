# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 70 — Chapter 1: Examining the Existing Structure
# Section: 1.2 Source Listing and AI Analysis Structure
# Run on: VM 230
# Script 3 of chapter 1 in this part

echo "===== VM230: PYTHON SOURCE FILE LIST ====="

find /opt/ai-defense-manager/app \
     /opt/ai-defense-manager/tests \
     -type f -name '*.py' -print | sort

echo
echo "FILES_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
