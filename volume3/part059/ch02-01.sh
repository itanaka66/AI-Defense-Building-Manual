# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 59 — Chapter 2: Issuing a Token
# Section: 2.1 CLI Arguments and the Destination
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager

echo "===== VM230: API TOKEN ISSUE ARGUMENT CHECK ====="

aidm-api-token issue --help

echo
echo "===== TOKEN STORAGE DIRECTORY CHECK ====="
namei -l /root
echo
echo "TOKEN_ISSUED=NO"
echo "DATABASE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
