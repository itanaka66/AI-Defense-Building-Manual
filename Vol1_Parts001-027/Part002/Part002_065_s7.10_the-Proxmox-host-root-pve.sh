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
