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
