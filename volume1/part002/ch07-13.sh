# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 2 — Chapter 7: Obtaining the Source IP and Prototyping an IP-Aware Filter
# Section: 7.10 Checking Against the Actual Log Format
# Run on: the Proxmox host (root@pve)
# Script 13 of chapter 7 in this part

pct exec 109 -- bash -c '
echo "===== EXISTING LOG PREFIX SAMPLES ====="

grep -h -E " LOG:| FATAL:" \
  /var/log/postgresql/postgresql-17-main.log \
  | tail -n 15 \
  | sed -E "s/(password authentication failed).*/\1 [REDACTED]/"

echo
echo "===== LOG LINE PREFIX SETTING ====="

runuser -u postgres -- psql -X -d postgres -Atc \
  "SHOW log_line_prefix;"
'
