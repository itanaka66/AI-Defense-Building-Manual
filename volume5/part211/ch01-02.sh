# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 1: Creating the Module
# Run on: LXC401
# Script 2 of chapter 1 in this part

python3 - <<'PY'
import importlib.util
from unittest.mock import patch, Mock

path = "/usr/local/libexec/firewall-executor-test/firewall_nftables.py"
spec = importlib.util.spec_from_file_location("firewall_nftables", path)
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

failed = Mock(returncode=1, stdout="", stderr="simulated failure")
with patch.object(m.subprocess, "run", return_value=failed) as run:
    try:
        m.run_nft(m.build_block_batch("8.8.8.8", 300))
        raise AssertionError("failure was accepted")
    except m.FirewallError as exc:
        assert str(exc) == "nft_command_rejected"
    assert run.call_count == 1
    assert run.call_args.args[0] == [m.NFT, "-f", "-"]

success = Mock(returncode=0, stdout="", stderr="")
with patch.object(m.subprocess, "run", return_value=success) as run:
    assert m.run_nft(m.build_block_batch("8.8.8.8", 300))
    assert run.call_count == 1

print("MOCKED_NFT_FAILURE: PASS")
print("FAIL_CLOSED: PASS")
print("MOCKED_NFT_SUCCESS: PASS")
print("REAL_NFTABLES_INVOKED: false")
PY
