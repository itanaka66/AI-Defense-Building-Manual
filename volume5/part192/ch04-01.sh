# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 192 — Chapter 4: Boundary Cases
# Run on: LXC401
# Script 1 of chapter 4 in this part

python3 -c '
import json,subprocess,tempfile
from pathlib import Path
source=Path("/usr/local/libexec/firewall-executor").read_text()
harness="""
import sys,types,runpy,io,json,subprocess,os
db=types.ModuleType("firewall_authorization_db")
class AuthorizationRegistrationError(Exception):
    pass
db.lookup_execution_claim=lambda operation_id,request_digest: TEST_RECORD
db.AuthorizationRegistrationError=AuthorizationRegistrationError
sys.modules["firewall_authorization_db"]=db
class FakeInput:
    buffer=io.BytesIO(json.dumps({"action":"inspect","operation_id":"00000000-0000-4000-8000-000000000001","request_digest":"a"*64}).encode())
    def isatty(self):
        return False
sys.stdin=FakeInput()
class FakeResult:
    returncode=0
    stdout=NFT_STDOUT
    stderr=""
def fake_run(*args,**kwargs):
    if NFT_EXCEPTION:
        raise RuntimeError("isolated_test_exception")
    return FakeResult()
subprocess.run=fake_run
os.geteuid=lambda:0
sys.argv=["executor.py"]
runpy.run_path(EXECUTOR_PATH,run_name="__main__")
"""
record={"operation_id":"00000000-0000-4000-8000-000000000001","ip":"8.8.8.8","status":"authorized","expires_at":4102444800,"request_digest":"a"*64,"claim":None}
def state(elements,rules=None):
    items=[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"],"elem":elements}}]
    if rules:
        items.extend(rules)
    return {"nftables":items}
bad_rule={"rule":{"family":"inet","table":"filter","chain":"input","handle":9,"expr":[{"unknown_statement":None}]}}
cases=[
("expiry_boolean",state([{"elem":{"val":"8.8.8.8","expires":True}}]),False,"nft_output_invalid",4),
("expiry_negative",state([{"elem":{"val":"8.8.8.8","expires":-1}}]),False,"nft_output_invalid",4),
("expiry_string",state([{"elem":{"val":"8.8.8.8","expires":"30"}}]),False,"nft_output_invalid",4),
("unknown_rule_structure",state([], [bad_rule]),False,None,0),
("nft_execution_exception",None,True,"nft_execution_failed",4),
]
for name,nft_state,raises,expected_error,expected_code in cases:
    with tempfile.TemporaryDirectory(prefix="inspect-boundary-") as directory:
        executor=Path(directory)/"executor.py"
        executor.write_text(source)
        runner=Path(directory)/"runner.py"
        values={"TEST_RECORD":record,"EXECUTOR_PATH":str(executor),"NFT_STDOUT":json.dumps(nft_state) if nft_state is not None else "","NFT_EXCEPTION":raises}
        runner.write_text("import sys\n"+"".join("%s=%r\n"%(key,value) for key,value in values.items())+harness)
        result=subprocess.run(["/usr/bin/python3",str(runner)],capture_output=True,text=True,timeout=5)
        lines=result.stdout.strip().splitlines()
        assert lines,(name,result.stderr)
        payload=json.loads(lines[-1])
        assert result.returncode==expected_code,(name,result.returncode,payload,result.stderr)
        if expected_error:
            assert payload.get("error")==expected_error,(name,payload)
        else:
            assert payload.get("candidate_drop_rule") is None,(name,payload)
            assert payload.get("mutated") is False,(name,payload)
        assert payload.get("mutated") is False,(name,payload)
        print(name+"=PASS")
print("boundary_cases_passed=5/5")
print("production_db_touched=NO")
print("real_nft_invoked=NO")
print("production_executor_modified=NO")
'
