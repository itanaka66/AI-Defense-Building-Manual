# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.5 Testing the Correlation Rule
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 8 in this part

qm guest exec 220 -- bash -c '
printf "%s\n" \
"{\"timestamp\":\"2026-11-18 07:01:01 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.10\"}" \
"{\"timestamp\":\"2026-11-18 07:01:02 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.10\"}" \
"{\"timestamp\":\"2026-11-18 07:01:03 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.10\"}" \
"{\"timestamp\":\"2026-11-18 07:01:04 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.10\"}" \
"{\"timestamp\":\"2026-11-18 07:01:05 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.20\"}" \
| /var/ossec/bin/wazuh-logtest \
| grep -E "id:|level:|description:|firedtimes:"
'
