# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 6 — Chapter 7: Deploying the Recursive-Search Version to Production
# Section: 7.3 Restarting and Checking
# Run on: security-core VM 220 (root)
# Script 7 of chapter 7 in this part

echo "=== COLLECTOR RUN / DB CONNECTION FLOW ==="
nl -ba /usr/local/lib/wazuh-collector/collector.py \
  | sed -n '450,545p;640,700p'
