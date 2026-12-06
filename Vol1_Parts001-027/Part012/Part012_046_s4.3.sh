curl -sS --max-time 5 http://127.0.0.1:8000/openapi.json | python3 -c 'import json,sys; d=json.load(sys.stdin); print(json.dumps(d["paths"],ensure_ascii=False,indent=2))'
