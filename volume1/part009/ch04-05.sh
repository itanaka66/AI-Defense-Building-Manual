# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 9 — Chapter 4: Ingesting the 19th and Returning to Normal Collection
# Section: 4.4 Checking the DB Table
# Run on: LXC 109 postgresql (root)
# Script 5 of chapter 4 in this part

sudo -u postgres psql -X -d security_workbench \
  -c '\dn+' \
  -c '\dt incident.*' \
  -c '\d+ incident.alert_events'
