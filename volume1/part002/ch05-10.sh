# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.10 End-to-End Forwarding Test
# Run on: the Proxmox host (root@pve)
# Script 10 of chapter 5 in this part

pct exec 109 -- bash -c '
printf "%s\n" \
  "{\"timestamp\":\"2026-11-18 15:25:00 JST\",\"event\":\"POSTGRESQL_WARNING\"}" \
  >> /var/log/postgresql-wazuh/events.log

echo "===== TEST EVENT ====="
tail -n 1 /var/log/postgresql-wazuh/events.log

echo
echo "===== FILE PERMISSIONS ====="
stat -c "%U:%G %a %n" /var/log/postgresql-wazuh/events.log
'
