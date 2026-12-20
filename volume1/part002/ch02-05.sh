# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 2: Preparing the Filter
# Section: 2.3 Creating the Filter Output Location
# Run on: the Proxmox host (root@pve)
# Script 5 of chapter 2 in this part

pct exec 109 -- bash -c '
install -d -o root -g wazuh -m 0750 /var/log/postgresql-wazuh
install -o root -g wazuh -m 0640 /dev/null /var/log/postgresql-wazuh/events.log

echo "===== FILTER DIRECTORY ====="
stat -c "%U:%G %a %n" /var/log/postgresql-wazuh

echo "===== FILTER OUTPUT FILE ====="
stat -c "%U:%G %a %n" /var/log/postgresql-wazuh/events.log

echo "===== WAZUH READ TEST ====="
runuser -u wazuh -- test -r /var/log/postgresql-wazuh/events.log \
  && echo "PASS: Wazuh can read filtered log" \
  || echo "FAIL: Wazuh cannot read filtered log"
'
