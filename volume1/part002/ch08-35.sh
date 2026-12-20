# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 8: Putting Per-Source-IP Correlation Detection into Production
# Section: 8.10 Final Check of Source-IP Correlation
# Run on: the Proxmox host (root@pve)
# Script 35 of chapter 8 in this part

pct exec 109 -- bash -c '
for i in 1 2 3 4 5; do
    echo "===== FINAL AUTH FAILURE TEST $i ====="
    PGPASSWORD="Wazuh-Invalid-Test-Only-2026" \
    psql -h 127.0.0.1 -p 5432 -U agent -d agent_memory \
      -c "SELECT 1;" >/dev/null 2>&1 || true
    sleep 1
done

echo "===== TEST COMPLETED ====="
'
