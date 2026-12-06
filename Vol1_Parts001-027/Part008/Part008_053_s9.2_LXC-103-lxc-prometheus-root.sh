echo "=== CURRENT SCRAPE JOBS ==="
grep -nE 'job_name:|targets:|remote_write:|192\.168\.0\.197' \
  /etc/prometheus/prometheus.yml
