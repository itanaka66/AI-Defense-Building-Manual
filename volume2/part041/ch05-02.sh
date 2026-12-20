# AI Autonomous Cyber Defense System Build Manual
# Volume 2, Part 41 — Chapter 5: Checking the Restored PostgreSQL
# Section: 5.2 Confirming Startup Has Finished
# Run on: pve
# Script 2 of chapter 5 in this part

echo "===== POSTGRESQL CLUSTER STATUS ====="
pct exec 310 -- pg_lsclusters

echo
echo "===== POSTGRESQL SERVICE DETAILS ====="
pct exec 310 -- systemctl status postgresql --no-pager -l

echo
echo "===== POSTGRESQL 17 SERVICE DETAILS ====="
pct exec 310 -- systemctl status postgresql@17-main --no-pager -l

echo
echo "===== POSTGRESQL STARTUP LOG ====="
pct exec 310 -- journalctl -u postgresql@17-main -n 80 --no-pager

echo
echo "===== POSTGRESQL SERVER LOG ====="
pct exec 310 -- tail -n 80 /var/log/postgresql/postgresql-17-main.log

echo
echo "===== POSTGRESQL PROCESS ====="
pct exec 310 -- ps -eo pid,ppid,stat,etime,args | grep -E '[p]ostgres|[p]ostmaster'

echo
echo "===== POSTGRESQL READINESS ====="
pct exec 310 -- pg_isready -h /var/run/postgresql -p 5432
