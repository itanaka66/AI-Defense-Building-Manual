# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 8 — Chapter 2: Checking the Current State of the Targets
# Section: 2.1 Data Arriving at VictoriaMetrics
# Run on: LXC 105 lxc-grafana (root)
# Script 1 of chapter 2 in this part

echo "=== UP TARGETS ==="
curl -sS --max-time 10 \
  'http://192.168.0.171:8428/api/v1/query?query=up' \
  | python3 -c '
import json,sys
d=json.load(sys.stdin)
for r in d.get("data",{}).get("result",[]):
    m=r["metric"]
    job=m.get("job","-")
    instance=m.get("instance","-")
    value=r["value"][1]
    print("{:<20} {:<30} UP={}".format(job,instance,value))
'
