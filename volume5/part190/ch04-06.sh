# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 190 — Chapter 4: Broken nft Output
# Section: 4.3 Checking
# Run on: LXC401
# Script 6 of chapter 4 in this part

python3 -c '
import os,sys,json,uuid,sqlite3,tempfile,subprocess,io,runpy,contextlib,shutil
from pathlib import Path
base=Path("/usr/local/libexec"); sys.path.insert(0,str(base))
import firewall_authorization_db as db
import firewall_authorization as auth
fd,path=tempfile.mkstemp(prefix="fw-inspect-shape-",suffix=".db",dir="/tmp"); os.close(fd)
exe=Path("/tmp/firewall-executor-shape-test")
shutil.copyfile(base/"firewall-executor",exe); os.chmod(exe,0o700)
old_path,old_run,old_lookup=db.DB_PATH,subprocess.run,db.lookup_execution_claim
old_in,old_out,old_argv=sys.stdin,sys.stdout,sys.argv[:]
try:
 db.DB_PATH=path
 c=sqlite3.connect(path)
 c.executescript("""
 CREATE TABLE operations(operation_id TEXT PRIMARY KEY,ip TEXT NOT NULL,created_at INTEGER NOT NULL,expires_at INTEGER NOT NULL,status TEXT NOT NULL,approval_id TEXT NOT NULL,audit_id TEXT NOT NULL,request_digest TEXT NOT NULL UNIQUE,authorization_jti TEXT NOT NULL UNIQUE);
 CREATE TABLE audit_events(event_id INTEGER PRIMARY KEY AUTOINCREMENT,operation_id TEXT NOT NULL REFERENCES operations(operation_id),event_type TEXT NOT NULL,event_at INTEGER NOT NULL,actor TEXT NOT NULL,details_json TEXT NOT NULL);
 """); c.close()
 now=int(__import__("time").time()); op=str(uuid.uuid4())
 p={"version":1,"issuer":auth.ISSUER,"audience":auth.AUDIENCE,"operation_id":op,"jti":"c"*64,"approval_id":"shape-a","audit_id":"shape-b","ip":"8.8.8.8","ttl":300,"issued_at":now,"token_expires_at":now+30,"block_expires_at":now+300,"effective_expires_at":now+300}
 reg=db.register_authorization(p,now=now); digest=reg["request_digest"]
 db.claim_execution(op,digest,str(uuid.uuid4()),now=now)
 bad={"error":"nft_output_invalid","code":4}
 cases=[
 ("nftables_null",{"nftables":None},bad),
 ("nftables_object",{"nftables":{}},bad),
 ("nftables_string",{"nftables":"bad"},bad),
 ("nftables_item_string",{"nftables":["bad"]},bad),
 ("nftables_item_null",{"nftables":[None]},bad),
 ("flags_null",{"nftables":[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":None,"elem":[]}}]},bad),
 ("flags_string",{"nftables":[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":"timeout","elem":[]}}]},bad),
 ("valid_set_absent",{"nftables":[{"metainfo":{"version":1}}]},{"state":"set_absent","code":0}),
 ("valid_set_present",{"nftables":[{"set":{"family":"inet","table":"filter","name":"dynamic_block_v4","type":"ipv4_addr","flags":["timeout"],"elem":[]}}]},{"state":"set_present","code":0})
 ]
 def invoke(payload):
  subprocess.run=lambda args,**kw:subprocess.CompletedProcess(args,0,json.dumps(payload),"")
  db.lookup_execution_claim=old_lookup
  req={"action":"inspect","operation_id":op,"request_digest":digest}
  class Input:
   def isatty(self):return False
   @property
   def buffer(self):return io.BytesIO(json.dumps(req).encode())
  sys.stdin,sys.stdout,sys.argv=Input(),io.StringIO(),[str(exe)]
  try:
   with contextlib.redirect_stdout(sys.stdout):
    try:runpy.run_path(str(exe),run_name="__main__"); code=0
    except SystemExit as e:code=e.code if type(e.code)is int else 0
   return json.loads(sys.stdout.getvalue().strip().splitlines()[-1]),code
  finally:sys.stdin,sys.stdout,sys.argv=old_in,old_out,old_argv
 for name,payload,expected in cases:
  result,code=invoke(payload)
  if "error" in expected:
   assert result.get("error")==expected["error"] and code==expected["code"],(name,result,code)
  else:
   assert result.get("firewall_state")==expected["state"] and code==expected["code"],(name,result,code)
  assert result.get("mutated") is False,name
  print(name+"=PASS")
 print("production_db_touched=NO")
 print("real_nft_invoked=NO")
 print("executor_source_modified=NO")
finally:
 db.DB_PATH=old_path; db.lookup_execution_claim=old_lookup; subprocess.run=old_run
 sys.stdin,sys.stdout,sys.argv=old_in,old_out,old_argv
 try:os.unlink(path)
 except FileNotFoundError:pass
 try:exe.unlink()
 except FileNotFoundError:pass
'
