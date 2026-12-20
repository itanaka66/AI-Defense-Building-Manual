# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.7 Creating the Integrated Filter and Switching Production to It
# Run on: the Proxmox host (root@pve)
# Script 22 of chapter 8 in this part

pct exec 109 -- bash -c '
diff -u \
  /usr/local/sbin/postgresql-wazuh-filter.py \
  /tmp/postgresql-wazuh-filter-integrated.py || true
'
