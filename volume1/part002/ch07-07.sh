# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.6 Confirming That the Temporary File Was Written to the End
# Run on: the Proxmox host (root@pve)
# Script 7 of chapter 7 in this part

pct exec 109 -- bash -c '
echo "===== TEMPORARY SCRIPT: LINE COUNT ====="
wc -l /tmp/postgresql-wazuh-filter-ip.py

echo
echo "===== TEMPORARY SCRIPT: LAST 100 LINES ====="
tail -n 100 /tmp/postgresql-wazuh-filter-ip.py

echo
echo "===== PYTHON SYNTAX CHECK ====="
python3 -m py_compile /tmp/postgresql-wazuh-filter-ip.py
echo "EXIT CODE: $?"
'
