python3 -c 'import json; d=json.load(open("/etc/filebeat/wazuh-template.json")); print(json.dumps(d.get("index_patterns"),ensure_ascii=False,indent=2))'
