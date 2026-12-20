# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 66 — Chapter 5: Can Wazuh Be Notified?
# Run on: VM 230
# Script 1 of chapter 5 in this part

echo "===== VM230: WAZUH AGENT AND JOURNAL INTEGRATION DISCOVERY ====="

echo
echo "--- 1. Wazuh agent package ---"
dpkg-query -W -f='${Status} ${Version}\n' wazuh-agent 2>&1 || true

echo
echo "--- 2. Wazuh agent service state ---"
systemctl show wazuh-agent.service \
  -p LoadState -p ActiveState -p SubState \
  -p MainPID -p NRestarts -p FragmentPath 2>&1

echo
echo "--- 3. Wazuh agent process ---"
pgrep -a -f 'wazuh-agentd|wazuh-logcollector|wazuh-modulesd' \
  || echo "NO_WAZUH_AGENT_PROCESS_FOUND"

echo
echo "--- 4. Wazuh configuration file metadata ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    stat -c '%A %a %U:%G %s %n' /var/ossec/etc/ossec.conf
    echo "WAZUH_CONFIG_EXISTS=YES"
else
    echo "WAZUH_CONFIG_EXISTS=NO"
fi

echo
echo "--- 5. Existing localfile collection configuration ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    awk '
      /<localfile>/ { inside=1; print; next }
      inside { 
        if ($0 ~ /<location>|<\/location>|<log_format>|<\/log_format>|<query>|<\/query>/)
          print
        if (/<\/localfile>/) { print; inside=0 }
      }
    ' /var/ossec/etc/ossec.conf
fi

echo
echo "--- 6. Wazuh journal/log collector related configuration references ---"
if [ -d /var/ossec/etc ]; then
    grep -RIlE 'journald|journalctl|/var/log/journal|ai-defense-fss' \
      /var/ossec/etc 2>/dev/null \
      | head -30 || true
fi

echo
echo "--- 7. Existing FSS verifier timer and service ---"
systemctl is-enabled ai-defense-fss-verify.timer 2>&1 || true
systemctl is-active ai-defense-fss-verify.timer 2>&1 || true
systemctl show ai-defense-fss-verify.service \
  -p Result -p ExecMainStatus -p ActiveState

echo
echo "READ_ONLY_DISCOVERY=YES"
echo "WAZUH_CONFIG_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "SECRETS_DISPLAYED=NO"
