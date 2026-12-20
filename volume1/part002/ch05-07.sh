# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 5: Detection Rules on the Manager Side
# Section: 5.7 Testing with wazuh-logtest
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 5 in this part

qm guest exec 220 -- bash -c '
printf "%s\n" \
  "{\"timestamp\":\"2026-11-18 15:20:00 JST\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
  "{\"timestamp\":\"2026-11-18 15:20:01 JST\",\"event\":\"POSTGRESQL_FATAL\"}" \
  "{\"timestamp\":\"2026-11-18 15:20:02 JST\",\"event\":\"POSTGRESQL_ERROR\"}" \
  "{\"timestamp\":\"2026-11-18 15:20:03 JST\",\"event\":\"POSTGRESQL_WARNING\"}" \
  "{\"timestamp\":\"2026-11-18 15:20:04 JST\",\"event\":\"POSTGRESQL_PANIC\"}" \
  | /var/ossec/bin/wazuh-logtest
'
