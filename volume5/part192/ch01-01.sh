# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 192 — Chapter 1: Four Normal Cases
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c '
import json,os,subprocess,tempfile,time
from pathlib import Path
source=Path("/usr/local/libexec/firewall-executor").read_text()
harness="""
import sys,types,runpy,io,json,subprocess,os
record=TEST_RECORD
nft_state=NFT_STATE
nft_returncode=NFT_RETURNCODE
lookup_error=LOOKUP_ERROR
db=types.ModuleType("firewall_authorization_db")
class AuthorizationRegistrationError(Exception):
    pass
def lookup_execution_claim(operation_id,request_digest):
    if lookup_error:
        raise AuthorizationRegistrationError(lookup_error)
    return record
db.lookup_execution_claim=lookup_execution_claim
db.AuthorizationRegistrationError=AuthorizationRegistrationError
sys.modules["firewall_authorization_db"]=db
class FakeInput:
    buffer=io.BytesIO(json.dumps({"action":"inspect","operation_id":"00000000-0000-4000-8000-000000000001","request_digest":"a"*64}).encode())
    def isatty(self):
        return False
sys.stdin=FakeInput()
class FakeResult:
    returncode=nft_returncode
    stdout=json.dumps(nft_state) if nft_state is not None else ""
    stderr=""
subprocess.run=lambda *args,**kwargs:FakeResult()
os.geteuid=lambda:0
sys.argv=["executor.py"]
runpy.run_path(EXECUTOR_PATH,run_name="__main__")
"""
now=int(time.time())
base={"operation_id":"00000000-0000-4000-8000-000000000001","ip":"8.8.8.8","status":"authorized","expires_at":now+300,"request_digest":"a"*64,"claim":None}
def state_with(items):
    return {"nftables":[{"metainfo":{"version":"1.1.3"}},*items]}
absent=state_with([])
set_only=state_with([{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"],"elem":[]}}])
set_member=state_with([{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"],"elem":[{"elem":{"val":"8.8.8.8","expires":120}}]}}])
target_rule={"rule":{"family":"inet","table":"filter","chain":"input","handle":3,"expr":[{"match":{"op":"==","left":{"payload":{"protocol":"ip","field":"saddr"}},"right":"@dynamic_block_v4"}},{"drop":None}]}}
cases=[
("set_absent",base,absent,0,{"firewall_state":"set_absent","set_membership":False,"candidate_drop_rule":None}),
("set_present_no_match",base,set_only,0,{"firewall_state":"set_present","set_membership":False,"candidate_drop_rule":False}),
("set_member_candidate_drop",base,state_with(set_member["nftables"]+[target_rule]),0,{"firewall_state":"set_present","set_membership":True,"candidate_drop_rule":True}),
("nft_unavailable",base,None,1,{"firewall_state":"unavailable","set_membership":None,"candidate_drop_rule":None}),
]
for name,record,state,rc,expected in cases:
    with tempfile.TemporaryDirectory(prefix="inspect-e2e-") as directory:
        executor=Path(directory)/"executor.py"
        executor.write_text(source)
        runner=Path(directory)/"runner.py"
        values={"TEST_RECORD":record,"NFT_STATE":state,"NFT_RETURNCODE":rc,"LOOKUP_ERROR":None,"EXECUTOR_PATH":str(executor)}
        setup="import sys\n"+"".join("%s=%r\n"%(key,value) for key,value in values.items())
        runner.write_text(setup+harness)
        result=subprocess.run(["/usr/bin/python3",str(runner)],capture_output=True,text=True,timeout=5)
        lines=result.stdout.strip().splitlines()
        assert lines,(name,result.stderr)
        payload=json.loads(lines[-1])
        assert result.returncode==0,(name,result.returncode,payload,result.stderr)
        for key,value in expected.items():
            assert payload.get(key)==value,(name,key,payload)
        assert payload.get("mutated") is False,name
        assert payload.get("authorization_state")=="active",name
        assert payload.get("claim_state")=="unclaimed",name
        print(name+"=PASS")
print("e2e_cases_passed=4/4")
print("production_db_touched=NO")
print("real_nft_invoked=NO")
print("production_executor_modified=NO")
'
