# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 67 — Chapter 1: Wazuh Manager and the Relay
# Section: 1.1 Configuration for Accepting Agents
# Run on: VM 220
# Script 1 of chapter 1 in this part

echo "===== VM220: WAZUH MANAGER RECEIVER PREFLIGHT ====="

echo
echo "--- 1. Host identity and OS ---"
hostname
id
. /etc/os-release
echo "$PRETTY_NAME"

echo
echo "--- 2. Wazuh manager package ---"
dpkg-query -W -f='${Status} ${Version}\n' wazuh-manager 2>&1 || true

echo
echo "--- 3. Wazuh manager service state ---"
systemctl show wazuh-manager.service \
  -p LoadState -p ActiveState -p SubState \
  -p MainPID -p NRestarts -p FragmentPath 2>&1

echo
echo "--- 4. Wazuh manager process summary ---"
pgrep -a -f 'wazuh-manager|wazuh-analysisd|wazuh-remoted|wazuh-db|wazuh-logcollector' \
  || echo "NO_WAZUH_MANAGER_PROCESS_FOUND"

echo
echo "--- 5. Manager configuration metadata ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    stat -c '%A %a %U:%G %s %n' /var/ossec/etc/ossec.conf
    echo "MANAGER_CONFIG_EXISTS=YES"
else
    echo "MANAGER_CONFIG_EXISTS=NO"
fi

echo
echo "--- 6. Agent connection configuration (selected non-secret fields) ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    grep -nE '<remote>|</remote>|<connection>|</connection>|<port>|</port>|<protocol>|</protocol>|<secure>|</secure>|<queue_size>|</queue_size>|<agents_disconnection_time>|</agents_disconnection_time>' \
      /var/ossec/etc/ossec.conf 2>/dev/null || true
fi

echo
echo "--- 7. Wazuh enrollment service configuration (non-secret fields only) ---"
if [ -f /var/ossec/etc/ossec.conf ]; then
    awk '
      /<auth>/ { inside=1; print; next }
      inside {
        if ($0 ~ /<disabled>|<\/disabled>|<use_source_ip>|<\/use_source_ip>|<force>|<\/force>|<purge>|<\/purge>|<use_password>|<\/use_password>|<port>|<\/port>/)
          print
        if (/<\/auth>/) { print; inside=0 }
      }
    ' /var/ossec/etc/ossec.conf
fi

echo
echo "--- 8. TLS Relay service state ---"
systemctl list-units --type=service --all --no-legend \
  | grep -iE 'relay|tls' || true

echo
echo "--- 9. TCP listener summary for relevant ports ---"
ss -lntp 2>/dev/null \
  | awk 'NR==1 || /:8765[[:space:]]|:1514[[:space:]]|:1515[[:space:]]/'

echo
echo "--- 10. Wazuh manager agent inventory (counts only) ---"
if [ -x /var/ossec/bin/agent_control ]; then
    /var/ossec/bin/agent_control -l 2>&1 \
      | awk '
          /ID:/ { total++ }
          /Active/ { active++ }
          /Disconnected/ { disconnected++ }
          END {
            printf "AGENT_LIST_ENTRIES=%d\n", total
            printf "ACTIVE_LINES=%d\n", active
            printf "DISCONNECTED_LINES=%d\n", disconnected
          }'
else
    echo "AGENT_CONTROL_NOT_FOUND"
fi

echo
echo "--- 11. Wazuh manager recent service status ---"
systemctl show wazuh-manager.service \
  -p Result -p ExecMainStatus -p ActiveEnterTimestamp \
  -p ActiveState -p SubState

echo
echo "READ_ONLY_PREFLIGHT=YES"
echo "CONFIGURATION_MODIFIED=NO"
echo "SERVICES_RESTARTED=NO"
echo "SECRETS_DISPLAYED=NO"
