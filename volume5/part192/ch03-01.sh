# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 192 — Chapter 3: Error Cases
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 -c '
import json,subprocess,tempfile
from pathlib import Path
source=Path("/usr/local/libexec/firewall-executor").read_text()
harness="""
import sys,types,runpy,io,json,subprocess,os
db=types.ModuleType("firewall_authorization_db")
class AuthorizationRegistrationError(Exception):
    pass
def lookup_execution_claim(operation_id,request_digest):
    if LOOKUP_ERROR:
        raise AuthorizationRegistrationError(LOOKUP_ERROR)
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
    returncode=NFT_RETURNCODE
    stdout=NFT_STDOUT
    stderr=""
subprocess.run=lambda *args,**kwargs:FakeResult()
os.geteuid=lambda:0
sys.argv=["executor.py"]
runpy.run_path(EXECUTOR_PATH,run_name="__main__")
"""
record={"operation_id":"00000000-0000-4000-8000-000000000001","ip":"8.8.8.8","status":"authorized","expires_at":4102444800,"request_digest":"a"*64,"claim":None}
valid={"nftables":[{"metainfo":{"version":"1.1.3"}},{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"],"elem":[]}}]}
duplicate={"nftables":[valid["nftables"][1],valid["nftables"][1]]}
bad_definition={"nftables":[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":[],"elem":[]}}]}
bad_elements={"nftables":[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"],"elem":"invalid"}}]}
bad_ip={**record,"ip":"192.168.1.1"}
duplicate_ip={"nftables":[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"],"elem":[{"elem":{"val":"8.8.8.8","expires":100}},{"elem":{"val":"8.8.8.8","expires":90}}]}}]}
cases=[
("db_lookup_error",record,json.dumps(valid),0,"test_db_failure",2,"db"),
("malformed_json",record,"{",0,"nft_output_invalid",4,"nft"),
("invalid_structure",record,json.dumps({"nftables":{}}),0,"nft_output_invalid",4,"nft"),
("duplicate_set",record,json.dumps(duplicate),0,"nft_output_invalid",4,"nft"),
("bad_set_definition",record,json.dumps(bad_definition),0,"nft_output_invalid",4,"nft"),
("bad_elements",record,json.dumps(bad_elements),0,"nft_output_invalid",4,"nft"),
("private_authorized_ip",bad_ip,json.dumps(valid),0,"nft_output_invalid",4,"nft"),
("duplicate_ip_elements",record,json.dumps(duplicate_ip),0,"nft_output_invalid",4,"nft"),
]
for name,test_record,stdout,rc,expected_error,expected_code,kind in cases:
    with tempfile.TemporaryDirectory(prefix="inspect-errors-") as directory:
        executor=Path(directory)/"executor.py"
        executor.write_text(source)
        runner=Path(directory)/"runner.py"
        values={"TEST_RECORD":test_record,"EXECUTOR_PATH":str(executor),"NFT_STDOUT":stdout,"NFT_RETURNCODE":rc,"LOOKUP_ERROR":"test_db_failure" if kind=="db" else None}
        setup="import sys\n"+"".join("%s=%r\n"%(key,value) for key,value in values.items())
        runner.write_text(setup+harness)
        result=subprocess.run(["/usr/bin/python3",str(runner)],capture_output=True,text=True,timeout=5)
        lines=result.stdout.strip().splitlines()
        assert lines,(name,result.stderr)
        payload=json.loads(lines[-1])
        assert result.returncode==expected_code,(name,result.returncode,payload,result.stderr)
        assert payload.get("error")==expected_error,(name,payload)
        assert payload.get("mutated") is False,(name,payload)
        print(name+"=PASS")
print("error_cases_passed=8/8")
print("production_db_touched=NO")
print("real_nft_invoked=NO")
print("production_executor_modified=NO")
'
