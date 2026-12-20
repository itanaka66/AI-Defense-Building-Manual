# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 8: Measuring the Ingestion Delay Again
# Section: 8.1 Preparing a Role for Aggregation
# Run on: LXC 109 postgresql (root)
# Script 3 of chapter 8 in this part

sudo -u postgres psql -X -d security_workbench -v ON_ERROR_STOP=1 -c "
GRANT USAGE ON SCHEMA incident TO dbadmin;
GRANT SELECT ON TABLE incident.alert_events TO dbadmin;
"
