# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.10 Checking That the Agents Reconnect
# Run on: the Proxmox host (root@pve)
# Script 12 of chapter 6 in this part

echo "===== WAZUH AGENT CONNECTION LOG ====="
grep -Ei "connect|disconnect|error|critical|server|duplicate|key" \
  /var/ossec/logs/ossec.log | tail -n 50

echo
echo "===== MANAGER CONFIGURATION ====="
grep -n -A 8 '<server>' /var/ossec/etc/ossec.conf

echo
echo "===== TCP 1514 CONNECTIVITY ====="
timeout 5 bash -c '</dev/tcp/192.168.0.220/1514' \
  && echo "TCP 1514 CONNECT OK" \
  || echo "TCP 1514 CONNECT FAILED"
