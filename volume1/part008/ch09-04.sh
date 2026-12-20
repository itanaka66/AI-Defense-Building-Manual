# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 9: Adding Monitoring of Prometheus (LXC 103) Itself
# Section: 9.2 Adding and Applying the Job
# Run on: LXC 103 lxc-prometheus (root)
# Script 4 of chapter 9 in this part

echo "=== CURRENT SCRAPE JOBS ==="
grep -nE 'job_name:|targets:|remote_write:|192\.168\.0\.197' \
  /etc/prometheus/prometheus.yml
