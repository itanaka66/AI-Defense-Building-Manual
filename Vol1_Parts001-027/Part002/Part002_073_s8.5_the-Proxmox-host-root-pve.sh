qm guest exec 220 -- bash -c '
printf "%s\n" \
"{\"timestamp\":\"2026-11-18 07:00:01 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.10\"}" \
"{\"timestamp\":\"2026-11-18 07:00:02 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.10\"}" \
"{\"timestamp\":\"2026-11-18 07:00:03 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.10\"}" \
"{\"timestamp\":\"2026-11-18 07:00:04 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.10\"}" \
"{\"timestamp\":\"2026-11-18 07:00:05 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\",\"srcip\":\"192.0.2.10\"}" \
| /var/ossec/bin/wazuh-logtest
'
