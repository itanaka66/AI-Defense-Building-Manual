# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 31 — Chapter 6: Checks Before Waiting for the Switch
# Section: 6.2 Wazuh's Version and Settings
# Run on: VM 220
# Script 5 of chapter 6 in this part

grep -n -A8 -B4 -E 'jsonout_output|alerts_log|log_alert_level' /var/ossec/etc/ossec.conf
