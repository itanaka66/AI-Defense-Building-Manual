# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 36 — Chapter 1: Connectivity and the Collector's Settings
# Section: 1.1 Can We Connect?
# Run on: VM 220
# Script 1 of chapter 1 in this part

echo "===== POSTGRESQL CONNECTIVITY ====="
pg_isready -h 192.168.0.151 -p 5432 -t 5
echo "PG_ISREADY_EXIT=$?"
