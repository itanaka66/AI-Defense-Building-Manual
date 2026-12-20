# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 211 — Chapter 1: Creating the Module
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 - <<'PY'
import ast
from pathlib import Path

path = Path("/usr/local/libexec/firewall-executor-test/firewall_nftables.py")
if path.exists():
    raise SystemExit("ABORT: target_exists")

source = """#!/usr/bin/python3
import ipaddress
import re
import subprocess

NFT = "/usr/sbin/nft"
FAMILY = "inet"
TABLE = "filter"
CHAIN = "input"
SET = "dynamic_block_v4"
MAX_TTL = 900


class FirewallError(Exception):
    pass


def validate_target(ip, ttl):
    if not isinstance(ip, str):
        raise FirewallError("invalid_ip")
    try:
        address = ipaddress.ip_address(ip)
    except ValueError as exc:
        raise FirewallError("invalid_ip") from exc
    if address.version != 4 or not address.is_global:
        raise FirewallError("ip_not_permitted")
    if type(ttl) is not int or not 1 <= ttl <= MAX_TTL:
        raise FirewallError("invalid_ttl")
    return str(address)


def build_install_batch():
    return (
        "add set inet filter dynamic_block_v4 { type ipv4_addr; "
        "flags timeout; timeout 900s; }\\n"
        "insert rule inet filter input ip saddr "
        "@dynamic_block_v4 drop comment \\"ai-defense-dynamic-block\\"\\n"
    )


def build_block_batch(ip, ttl):
    address = validate_target(ip, ttl)
    return (
        "add element inet filter dynamic_block_v4 { "
        + address + " timeout " + str(ttl) + "s }\\n"
    )


def build_unblock_batch(ip):
    address = validate_target(ip, 1)
    return (
        "delete element inet filter dynamic_block_v4 { "
        + address + " }\\n"
    )


def run_nft(batch, timeout=5):
    if not isinstance(batch, str) or not batch or len(batch) > 2048:
        raise FirewallError("invalid_nft_batch")
    try:
        result = subprocess.run(
            [NFT, "-f", "-"],
            input=batch,
            capture_output=True,
            text=True,
            timeout=timeout,
            check=False,
        )
    except Exception as exc:
        raise FirewallError("nft_execution_failed") from exc
    if result.returncode != 0:
        raise FirewallError("nft_command_rejected")
    return True


def inspect_set():
    try:
        result = subprocess.run(
            [NFT, "-j", "list", "set", FAMILY, TABLE, SET],
            capture_output=True,
            text=True,
            timeout=5,
            check=False,
        )
    except Exception as exc:
        raise FirewallError("nft_inspection_failed") from exc
    if result.returncode != 0:
        raise FirewallError("dynamic_set_unavailable")
    return result.stdout


def inspect_block(ip):
    address = validate_target(ip, 1)
    raw = inspect_set()
    import json
    try:
        state = json.loads(raw)
    except Exception as exc:
        raise FirewallError("nft_output_invalid") from exc
    for item in state.get("nftables", []):
        element = item.get("element") if isinstance(item, dict) else None
        if not isinstance(element, dict):
            continue
        values = element.get("elem", [])
        if not isinstance(values, list):
            continue
        for value in values:
            if isinstance(value, str) and value == address:
                return True
            if isinstance(value, dict) and value.get("val") == address:
                return True
    return False
"""

ast.parse(source)
compile(source, str(path), "exec")
path.write_text(source, encoding="utf-8")
path.chmod(0o750)
print("SOURCE_CREATED:", path)
print("AST_VALIDATION: PASS")
print("COMPILE_VALIDATION: PASS")
print("NFTABLES_INVOKED: false")
PY
