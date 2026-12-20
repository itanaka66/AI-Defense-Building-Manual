# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 86 — Chapter 2: The Scheduled CLI and Timer
# Section: 2.1 Not Adding It to an Existing Timer
# Run on: VM 230
# Script 3 of chapter 2 in this part

cd /opt/ai-defense-manager || exit 1

echo "===== CREDENTIAL PATH PERMISSIONS ====="
for p in \
  /etc/ai-defense-manager \
  /etc/ai-defense-manager/credentials \
  /etc/ai-defense-manager/credentials/relay-ca.crt \
  /etc/ai-defense-manager/credentials/relay-api.token
do
  if [ -e "$p" ]; then
    stat -c '%A %a %U:%G %n' "$p"
  else
    echo "MISSING: $p"
  fi
done

echo
echo "===== AI-DEFENSE USER READ ACCESS ====="
for p in \
  /etc/ai-defense-manager/credentials/relay-ca.crt \
  /etc/ai-defense-manager/credentials/relay-api.token
do
  if [ -r "$p" ] && runuser -u ai-defense -- test -r "$p"; then
    echo "READABLE_BY_SERVICE_USER: $(basename "$p")"
  else
    echo "NOT_READABLE_BY_SERVICE_USER: $(basename "$p")"
  fi
done

echo
echo "===== CONFIG FIELD DEFINITIONS ====="
grep -n -E 'ollama_base_url|wazuh_relay_base_url|wazuh_relay_ca_file|wazuh_relay_token_file' \
  app/core/config.py

echo
echo "===== SERVICE USER GROUPS ====="
id ai-defense

echo
echo "===== ACCESS CHECK COMPLETE ====="
