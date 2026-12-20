# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.11 Correlation Test over the Actual Forwarding Path
# Run on: the Proxmox host (root@pve)
# Script 14 of chapter 6 in this part

pct exec 109 -- bash -c '
for i in 1 2 3 4 5; do
  printf "{\"timestamp\":\"2026-11-18 15:34:%02d JST\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}\n" "$i" \
    >> /var/log/postgresql-wazuh/events.log
done

echo "===== SYNTHETIC TEST EVENTS ====="
tail -n 5 /var/log/postgresql-wazuh/events.log
'
