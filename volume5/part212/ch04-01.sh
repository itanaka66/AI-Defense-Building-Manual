# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 212 — Chapter 4: Unblocking with a Lock
# Run on: LXC401
# Script 1 of chapter 4 in this part

python3 - <<'PY'
from pathlib import Path
import ast
import shutil

p = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
s = p.read_text()

assert s.count("def block_ip(ip, ttl):") == 1
assert "def unblock_ip(ip):" not in s
assert s.count('lock_path = "/run/lock/firewall-executor-test-block.lock"') == 1

backup = p.with_name(p.name + ".pre-unblock-lock-20261218")
assert not backup.exists()
shutil.copy2(p, backup)

addition = '''

def unblock_ip(ip):
    address = validate_target(ip, 1)
    lock_path = "/run/lock/firewall-executor-test-block.lock"
    try:
        with open(lock_path, "a") as lock_file:
            fcntl.flock(lock_file.fileno(), fcntl.LOCK_EX)
            before = inspect_block_details(address)
            if not before["present"]:
                raise FirewallError("block_not_found")
            run_nft(build_unblock_batch(address))
            after = inspect_block_details(address)
            if after["present"]:
                raise FirewallError("nft_unblock_verification_failed")
            return after
    except FirewallError:
        raise
    except Exception as exc:
        raise FirewallError("nft_unblock_execution_failed") from exc
'''

updated = s + addition
ast.parse(updated)
compile(updated, str(p), "exec")
p.write_text(updated)

check = p.read_text()
ast.parse(check)
compile(check, str(p), "exec")
assert "def unblock_ip(ip):" in check
assert "block_not_found" in check
assert check.count('lock_path = "/run/lock/firewall-executor-test-block.lock"') == 2

print("BACKUP_CREATED:", backup)
print("SOURCE_UPDATED: true")
print("SHARED_LOCK: PASS")
print("AST_PARSE: PASS")
print("COMPILE: PASS")
print("NFTABLES_INVOKED: false")
PY
