# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 3: Creating the Filter and Running It as a Service
# Section: 3.3 Confirming That the File Was Written to the End
# Run on: the Proxmox host (root@pve)
# Script 2 of chapter 3 in this part

pct exec 109 -- bash -c '
echo "===== SCRIPT LINE COUNT ====="
wc -l /usr/local/sbin/postgresql-wazuh-filter.py

echo "===== SCRIPT END ====="
tail -n 50 /usr/local/sbin/postgresql-wazuh-filter.py

echo "===== MAIN FUNCTION CHECK ====="
grep -nE "^def main|^if __name__|output.write|source.readline|source.seek" \
  /usr/local/sbin/postgresql-wazuh-filter.py || true
'
