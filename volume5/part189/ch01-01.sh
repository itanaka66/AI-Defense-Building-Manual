# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 189 — Chapter 1: Adding inspect
# Section: 1.1 The First Version
# Run on: LXC401
# Script 1 of chapter 1 in this part

python3 -c '
from pathlib import Path
import shutil
import os

p = Path("/usr/local/libexec/firewall-executor")
backup = Path(str(p) + ".pre-inspect")
source = p.read_text()
marker = "\n    else:\n        output({\"ok\": False, \"error\": \"unsupported_action\"}, 2)\n"

if source.count(marker) != 1:
    raise SystemExit("ABORT: unsupported_action_marker_not_unique")
if "elif action == \"inspect\":" in source:
    raise SystemExit("ABORT: inspect_already_exists")
if backup.exists():
    raise SystemExit("ABORT: backup_already_exists")

lines = [
    "",
    "    elif action == \"inspect\":",
    "        if set(request) != {\"action\", \"operation_id\", \"request_digest\"}:",
    "            output({\"ok\": False, \"error\": \"unexpected_fields\"}, 2)",
    "        if __import__(\"os\").geteuid() != 0:",
    "            output({\"ok\": False, \"error\": \"root_required\"}, 3)",
    "        try:",
    "            from firewall_authorization_db import lookup_execution_claim, AuthorizationRegistrationError",
    "            record = lookup_execution_claim(request[\"operation_id\"], request[\"request_digest\"])",
    "        except AuthorizationRegistrationError as exc:",
    "            code = str(exc)",
    "            output({\"ok\": False, \"action\": \"inspect\", \"error\": code, \"mutated\": False}, 4 if code == \"claim_schema_missing\" else 2)",
    "        except Exception:",
    "            output({\"ok\": False, \"error\": \"inspect_database_failed\", \"mutated\": False}, 4)",
    "        if record is None:",
    "            output({\"ok\": False, \"action\": \"inspect\", \"error\": \"not_found\", \"mutated\": False})",
    "        try:",
    "            result = subprocess.run([NFT, \"-j\", \"list\", \"table\", \"inet\", \"filter\"], capture_output=True, text=True, timeout=5, check=False)",
    "        except Exception:",
    "            output({\"ok\": False, \"error\": \"nft_execution_failed\", \"mutated\": False}, 4)",
    "        if result.returncode != 0:",
    "            output({\"ok\": True, \"action\": \"inspect\", \"authorization\": record, \"firewall_state\": \"unavailable\", \"blocked\": None, \"mutated\": False})",
    "        try:",
    "            state = json.loads(result.stdout)",
    "            sets = [item[\"set\"] for item in state.get(\"nftables\", []) if isinstance(item, dict) and isinstance(item.get(\"set\"), dict) and item[\"set\"].get(\"name\") == \"dynamic_block_v4\" and item[\"set\"].get(\"table\") == \"filter\" and item[\"set\"].get(\"family\") == \"inet\"]",
    "            if len(sets) == 0:",
    "                output({\"ok\": True, \"action\": \"inspect\", \"authorization\": record, \"firewall_state\": \"unavailable\", \"blocked\": None, \"mutated\": False})",
    "            if len(sets) != 1 or sets[0].get(\"type\") != \"ipv4_addr\" or \"timeout\" not in sets[0].get(\"flags\", []):",
    "                raise ValueError(\"unexpected_set_definition\")",
    "            elements = sets[0].get(\"elem\", [])",
    "            if not isinstance(elements, list):",
    "                raise ValueError(\"invalid_elements\")",
    "            matches = [item[\"elem\"] for item in elements if isinstance(item, dict) and isinstance(item.get(\"elem\"), dict) and item[\"elem\"].get(\"val\") == record[\"ip\"]]",
    "            if len(matches) > 1:",
    "                raise ValueError(\"duplicate_ip_elements\")",
    "            element = matches[0] if matches else None",
    "            remaining = element.get(\"expires\") if element is not None else None",
    "            if element is not None and (type(remaining) is not int or remaining < 0):",
    "                raise ValueError(\"invalid_element_expiry\")",
    "        except SystemExit:",
    "            raise",
    "        except Exception:",
    "            output({\"ok\": False, \"error\": \"nft_output_invalid\", \"mutated\": False}, 4)",
    "        active = element is not None and remaining > 0",
    "        output({\"ok\": True, \"action\": \"inspect\", \"authorization\": record, \"firewall_state\": \"present\" if active else \"absent\", \"blocked\": active, \"remaining_seconds\": remaining, \"mutated\": False})",
]
updated = source.replace(marker, "\n".join(lines) + marker, 1)
compile(updated, str(p), "exec")
shutil.copy2(p, backup)
tmp = p.with_name(p.name + ".tmp")
tmp.write_text(updated)
os.chmod(tmp, p.stat().st_mode)
os.replace(tmp, p)
compile(p.read_text(), str(p), "exec")
print("backup_created=PASS")
print("inspect_action=ADDED")
print("python_syntax=PASS")
'
