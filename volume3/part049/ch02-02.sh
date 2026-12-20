# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 49 — Chapter 2: Fixing the Relay
# Section: 2.2 Reading the Parts to Fix
# Run on: VM 220
# Script 2 of chapter 2 in this part

echo "===== AI DEFENSE RELAY: PRE-EDIT SOURCE REVIEW ====="

cd /opt/ai-defense-relay

echo
echo "--- Field allowlist and sanitizer definitions ---"
grep -n -E 'ALLOWED_FIELDS|def sanitize_alert|def .*alert|def .*event' relay.py

echo
echo "--- Relevant source sections ---"
nl -ba relay.py | sed -n '1,250p'

echo
echo "--- Backup integrity recheck ---"
sha256sum relay.py \
  /var/backups/ai-defense-relay/20261123-044701/relay.py

echo
echo "SOURCE_MODIFIED=NO"
echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
