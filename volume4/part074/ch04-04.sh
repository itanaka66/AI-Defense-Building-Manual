# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 74 — Chapter 4: Restarting the Wazuh Manager
# Section: 4.3 Whether Alerts Are Being Created
# Run on: VM 220
# Script 4 of chapter 4 in this part

echo "===== 1. WAZUH DAEMON STATUS ====="
/var/ossec/bin/wazuh-control status

echo
echo "===== 2. REGISTERED AGENT STATUS ====="
/var/ossec/bin/agent_control -lc

echo
echo "===== 3. ALERT FILE METADATA ====="
stat -c '%n SIZE=%s MODIFIED=%y OWNER=%U:%G MODE=%a' \
  /var/ossec/logs/alerts/alerts.json \
  /var/ossec/logs/alerts/alerts.log

echo
echo "===== 4. RECENT ALERT SUMMARY (NO RAW EVENT CONTENT) ====="
if [ -s /var/ossec/logs/alerts/alerts.json ]; then
  tail -100 /var/ossec/logs/alerts/alerts.json |
  jq -s '{
    parsed_events: length,
    latest_timestamp: (map(.timestamp // empty) | last // null),
    severity_counts: (group_by(.rule.level // "unknown") |
      map({level: (.[0].rule.level // "unknown"), count: length})),
    agent_names_present: (map(select(.agent.name? != null)) | length),
    source_ip_present: (map(select(.data.srcip? != null)) | length),
    destination_ip_present: (map(select(.data.dstip? != null)) | length)
  }'
else
  echo "ALERT_FILE_EMPTY_OR_MISSING"
fi

echo
echo "===== CHECK COMPLETE ====="
