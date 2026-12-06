qm guest exec 220 -- bash -c '
printf "%s\n" \
"{\"timestamp\":\"2026-11-18 07:02:01 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
"{\"timestamp\":\"2026-11-18 07:02:02 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
"{\"timestamp\":\"2026-11-18 07:02:03 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
"{\"timestamp\":\"2026-11-18 07:02:04 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
"{\"timestamp\":\"2026-11-18 07:02:05 UTC\",\"event\":\"POSTGRESQL_AUTH_FAILURE\"}" \
| /var/ossec/bin/wazuh-logtest
'
