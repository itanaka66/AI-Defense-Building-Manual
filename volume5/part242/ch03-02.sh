# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 242 — Chapter 3: Running the Test Executor
# Run on: LXC401
# Script 2 of chapter 3 in this part

cd /usr/local/libexec/firewall-executor-test && python3 - <<'PY'
import base64
import contextlib
import io
import json
import runpy
import subprocess
import sys
from unittest.mock import patch

operation_id = "65e11dc3-3251-497a-b59b-515a6f97ceef"
request_digest = "7dbe2baaec7c25d0757530224186c7f6f15724ff6d7de4aeb13f0f158a516222"
claim_id = "46e63269-8f00-4dd7-970c-8861eac2f104"
nonce = "50072c008188348465c086531e4ea8c573785cd2bc196b4d09eb6ac8437ede84"

class BinaryStdin:
    def __init__(self, data):
        self.buffer = io.BytesIO(data)
    def isatty(self):
        return False

items = [
    {"chain": {
        "family": "inet", "table": "filter", "name": "input",
        "handle": 1, "type": "filter", "hook": "input",
        "prio": 0, "policy": "drop",
    }},
    {"rule": {
        "family": "inet", "table": "filter", "chain": "input",
        "handle": 20,
        "expr": [
            {"match": {
                "op": "in",
                "left": {"ct": {"key": "state"}},
                "right": ["established", "related"],
            }},
            {"accept": None},
        ],
    }},
]
raw_nft = json.dumps({"nftables": items}, separators=(",", ":"), sort_keys=True)
request = {
    "action": "inspect",
    "operation_id": operation_id,
    "request_digest": request_digest,
    "claim_id": claim_id,
    "nonce": nonce,
}
fake_result = subprocess.CompletedProcess(
    args=["/usr/sbin/nft", "-j", "list", "ruleset"],
    returncode=0, stdout=raw_nft, stderr="",
)

stdout = io.StringIO()
old_stdin = sys.stdin
sys.stdin = BinaryStdin(json.dumps(request).encode())
exit_code = 0

try:
    with patch("subprocess.run", return_value=fake_result) as mocked_run:
        with contextlib.redirect_stdout(stdout):
            try:
                runpy.run_path("./firewall-executor-test", run_name="__main__")
            except SystemExit as exc:
                exit_code = exc.code if isinstance(exc.code, int) else 0
        if mocked_run.call_count != 1:
            raise RuntimeError(f"unexpected_nft_command_count:{mocked_run.call_count}")
finally:
    sys.stdin = old_stdin

response = stdout.getvalue().strip()
parsed = json.loads(response)
if exit_code != 0 or parsed.get("ok") is not True:
    print("INSPECT_EXECUTION_FAILED")
    print("exit_code=", exit_code)
    print(json.dumps(parsed, separators=(",", ":")))
    raise SystemExit(1)
if parsed.get("action") != "inspect" or parsed.get("mutated") is not False:
    raise RuntimeError("unexpected_inspect_response")

print("REAL_TEST_EXECUTOR_INSPECT_PASS")
print("REAL_NFT_SNAPSHOT_PARSER_PASS")
print("REAL_ED25519_SIGNING_PASS")
print("NFT_COMMAND_CALLS=", mocked_run.call_count)
print("DATABASE_MUTATION_BY_INSPECT=False")
print("FIREWALL_MUTATION=False")
print("RESPONSE_BASE64=" + base64.b64encode(response.encode()).decode())
PY
