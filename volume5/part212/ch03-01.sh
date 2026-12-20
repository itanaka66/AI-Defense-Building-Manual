# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 212 — Chapter 3: Blocking with a Lock
# Run on: LXC401
# Script 1 of chapter 3 in this part

python3 - <<'PY'
from pathlib import Path
import ast
import shutil

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
s = p.read_text()

assert s.count("import subprocess\n") == 1
assert "import fcntl\n" not in s
assert "\ndef block_ip(" not in s

backup = p.with_name(p.name + ".pre-block-lock-20261218")
assert not backup.exists()
shutil.copy2(p, backup)

updated = s.replace(
    "import subprocess\n",
    "import subprocess\nimport fcntl\n",
    1,
)

addition = '''

def block_ip(ip, ttl):
    address = validate_target(ip, ttl)
    lock_path = "/run/lock/firewall-executor-test-block.lock"
    try:
        with open(lock_path, "a") as lock_file:
            fcntl.flock(lock_file.fileno(), fcntl.LOCK_EX)
            before = inspect_block_details(address)
            if before["present"]:
                raise FirewallError("block_already_exists")
            run_nft(build_block_batch(address, ttl))
            after = inspect_block_details(address)
            if not after["present"]:
                raise FirewallError("nft_block_verification_failed")
            if after["expires_ms"] > ttl:
                raise FirewallError("nft_block_ttl_unexpected")
            return after
    except FirewallError:
        raise
    except Exception as exc:
        raise FirewallError("nft_block_execution_failed") from exc
'''

updated += addition
ast.parse(updated)
compile(updated, str(p), "exec")
p.write_text(updated)

check = p.read_text()
ast.parse(check)
compile(check, str(p), "exec")
assert "def block_ip(ip, ttl):" in check
assert "block_already_exists" in check

print("BACKUP_CREATED:", backup)
print("SOURCE_UPDATED: true")
print("BLOCK_LOCK: fcntl.flock")
print("AST_PARSE: PASS")
print("COMPILE: PASS")
print("NFTABLES_INVOKED: false")
PY
