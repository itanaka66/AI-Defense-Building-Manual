# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 2: The Table and Permissions
# Section: 2.1 Table Structure
# Run on: postgresql
# Script 1 of chapter 2 in this part

sudo -u postgres psql -X -d security_workbench -P pager=off -c '\d+ incident.alert_events'
