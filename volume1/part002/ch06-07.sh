# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 6: Correlation Detection of Authentication Failures
# Section: 6.7 Correlation Test with wazuh-logtest
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 6 in this part

qm guest exec 220 -- bash -c '
printf "%s\n" \
  "{\"timestamp\":\"2026-11-18 15:31:01 JST\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
  "{\"timestamp\":\"2026-11-18 15:31:02 JST\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
  "{\"timestamp\":\"2026-11-18 15:31:03 JST\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
  "{\"timestamp\":\"2026-11-18 15:31:04 JST\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
  "{\"timestamp\":\"2026-11-18 15:31:05 JST\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
  | /var/ossec/bin/wazuh-logtest
'
