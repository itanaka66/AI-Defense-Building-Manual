# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 73 — Chapter 4: Applying It to the Relay and Fetching
# Section: 4.3 Fetching from VM 230
# Run on: VM 230
# Script 5 of chapter 4 in this part

set -euo pipefail
cd /opt/ai-defense-manager

echo "===== 1. FETCH FUNCTION SIGNATURE ====="
sed -n '128,180p' app/services/wazuh_relay.py

echo
echo "===== 2. CREDENTIAL FILE METADATA ====="
for f in \
  /etc/ai-defense-manager/credentials/relay-ca.crt \
  /etc/ai-defense-manager/credentials/relay-api.token
do
  if [ -e "$f" ]; then
    stat -c 'PATH=%n OWNER=%U:%G MODE=%a SIZE=%s TYPE=%F' "$f"
  else
    echo "MISSING: $f"
  fi
done

echo
echo "===== 3. SERVICE ACCOUNT ====="
systemctl show ai-defense-manager.service \
  -p User -p Group -p ActiveState -p MainPID --no-pager

echo
echo "===== CREDENTIAL METADATA CHECK COMPLETE ====="
