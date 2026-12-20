# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 192 — Chapter 2: Authorization and Right-to-Execute States
# Run on: LXC401
# Script 1 of chapter 2 in this part

python3 -c '
import json,os,subprocess,tempfile,time
from pathlib import Path
source=Path("/usr/local/libexec/firewall-executor").read_text()
harness="""
import sys,types,runpy,io,json,subprocess,os
db=types.ModuleType("firewall_authorization_db")
class AuthorizationRegistrationError(Exception):
    pass
def lookup_execution_claim(operation_id,request_digest):
    return TEST_RECORD
db.lookup_execution_claim=lookup_execution_claim
db.AuthorizationRegistrationError=AuthorizationRegistrationError
sys.modules["firewall_authorization_db"]=db
class FakeInput:
    buffer=io.BytesIO(json.dumps({"action":"inspect","operation_id":"00000000-0000-4000-8000-000000000001","request_digest":"a"*64}).encode())
    def isatty(self):
        return False
sys.stdin=FakeInput()
class FakeResult:
    returncode=0
    stdout=json.dumps({"nftables":[{"metainfo":{"version":"1.1.3"}}]})
    stderr=""
subprocess.run=lambda *args,**kwargs:FakeResult()
os.geteuid=lambda:0
sys.argv=["executor.py"]
runpy.run_path(EXECUTOR_PATH,run_name="__main__")
"""
now=int(time.time())
base={"operation_id":"00000000-0000-4000-8000-000000000001","ip":"8.8.8.8","status":"authorized","expires_at":now+300,"request_digest":"a"*64,"claim":None}
cases=[
("authorization_expired",{**base,"expires_at":now-30},"expired","unclaimed"),
("authorization_invalid",{**base,"status":"pending"},"invalid","unclaimed"),
("claim_active",{**base,"claim":{"claim_id":"00000000-0000-4000-8000-000000000002","claimed_at":now-20,"lease_expires_at":now+30}},"active","active"),
("claim_expired",{**base,"claim":{"claim_id":"00000000-0000-4000-8000-000000000002","claimed_at":now-30,"lease_expires_at":now-1}},"active","expired"),
("claim_malformed_boolean",{**base,"claim":{"claim_id":"00000000-0000-4000-8000-000000000002","claimed_at":True,"lease_expires_at":now+30}},"active","invalid"),
]
for name,record,auth_expected,claim_expected in cases:
    with tempfile.TemporaryDirectory(prefix="inspect-state-") as directory:
        executor=Path(directory)/"executor.py"
        executor.write_text(source)
        runner=Path(directory)/"runner.py"
        values={"TEST_RECORD":record,"EXECUTOR_PATH":str(executor)}
        setup="import sys\n"+"".join("%s=%r\n"%(key,value) for key,value in values.items())
        runner.write_text(setup+harness)
        result=subprocess.run(["/usr/bin/python3",str(runner)],capture_output=True,text=True,timeout=5)
        lines=result.stdout.strip().splitlines()
        assert lines,(name,result.stderr)
        payload=json.loads(lines[-1])
        assert result.returncode==0,(name,result.returncode,payload,result.stderr)
        assert payload.get("authorization_state")==auth_expected,(name,payload)
        assert payload.get("claim_state")==claim_expected,(name,payload)
        assert payload.get("mutated") is False,(name,payload)
        print(name+"=PASS")
print("state_cases_passed=5/5")
print("production_db_touched=NO")
print("real_nft_invoked=NO")
print("production_executor_modified=NO")
'
