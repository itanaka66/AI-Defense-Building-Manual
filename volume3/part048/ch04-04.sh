# AI Autonomous Cyber Defense System Build Manual
# Volume 3, Part 48 — Chapter 4: Rewriting the Two Files
# Section: 4.3 Rewriting with the AST
# Run on: VM 230
# Script 4 of chapter 4 in this part

echo "===== AST-BASED WAZUH NORMALIZATION IMPLEMENTATION ====="

cd /opt/ai-defense-manager && venv/bin/python - <<'PY'
import ast
import hashlib
import re
from pathlib import Path

root = Path("/opt/ai-defense-manager")
backup = Path("/var/backups/ai-defense-manager/20261123-031115")

expected = {
    "app/services/wazuh_relay.py":
        "599b63978b10745223da8a9c7ce44e39003c864146facfbe518a170e764febcd",
    "app/services/event_sanitizer.py":
        "ecc8a9d46e75c833a0f478901518bb818fe05cdf1710f7d95bc33623f63fb7b4",
    "app/services/ai_analysis.py":
        "e5c83f063c0a23b8c99521571909dc90b77eea9d94108fa3ac7bd04ec79939bc",
}

for relative, expected_hash in expected.items():
    current_hash = hashlib.sha256((root / relative).read_bytes()).hexdigest()
    backup_hash = hashlib.sha256((backup / relative).read_bytes()).hexdigest()
    if current_hash != expected_hash or backup_hash != expected_hash:
        raise RuntimeError(f"Precondition failed: {relative}")

print("BACKUP_INTEGRITY=PASS")


def line_offset(source, line_number, column=0):
    lines = source.splitlines(keepends=True)
    return sum(len(line) for line in lines[:line_number - 1]) + column


# ------------------------------------------------------------
# Prepare Wazuh relay replacement using AST function boundaries.
# ------------------------------------------------------------
relay_path = root / "app/services/wazuh_relay.py"
relay_source = relay_path.read_text(encoding="utf-8")
relay_tree = ast.parse(relay_source)

relay_functions = [
    node for node in relay_tree.body
    if isinstance(node, ast.FunctionDef) and node.name == "_convert_alert"
]
if len(relay_functions) != 1:
    raise RuntimeError(
        f"Expected one top-level _convert_alert, found {len(relay_functions)}"
    )

new_relay_function = '''def _convert_alert(alert: dict) -> SecurityEvent:
    """Convert only the seven approved normalized Wazuh fields."""
    import re

    if not isinstance(alert, dict):
        raise ValueError("Alert must be an object")

    timestamp = alert.get("timestamp")
    level = alert.get("rule.level")
    rule_id = alert.get("rule.id")
    description = alert.get("rule.description")
    groups = alert.get("rule.groups")
    agent_id = alert.get("agent.id")

    if not isinstance(timestamp, str) or not timestamp or len(timestamp) > 64:
        raise ValueError("Invalid alert timestamp")

    if isinstance(level, bool) or not isinstance(level, int) or not 0 <= level <= 16:
        raise ValueError("Invalid Wazuh rule level")

    observed_at = datetime.fromisoformat(timestamp.replace("Z", "+00:00"))
    if observed_at.tzinfo is None or observed_at.utcoffset() is None:
        raise ValueError("Alert timestamp must include a timezone")

    if rule_id is not None:
        if not isinstance(rule_id, str) or not re.fullmatch(r"[0-9]{1,16}", rule_id):
            raise ValueError("Invalid rule ID")

    if description is not None:
        if not isinstance(description, str) or len(description) > 512:
            raise ValueError("Invalid rule description")

    if agent_id is not None:
        if not isinstance(agent_id, str) or not re.fullmatch(r"[0-9]{1,16}", agent_id):
            raise ValueError("Invalid agent ID")

    if not isinstance(groups, list) or len(groups) > 32:
        raise ValueError("Invalid Wazuh rule groups")

    normalized_groups = set()
    for group in groups:
        if not isinstance(group, str):
            raise ValueError("Invalid Wazuh rule group")
        normalized = group.strip().lower()
        if not normalized or len(normalized) > 64:
            raise ValueError("Invalid Wazuh rule group")
        if not re.fullmatch(r"[a-z0-9_-]+", normalized):
            raise ValueError("Invalid Wazuh rule group")
        normalized_groups.add(normalized)

    category_rules = (
        ({"pvedaemon", "proxmox-ve"}, "virtualization_management"),
        ({"pam", "authentication_success", "authentication_failed"}, "authentication"),
        ({"sshd"}, "remote_access"),
        ({"sudo"}, "privilege_escalation"),
        ({"useradd", "open-userdel"}, "account_management"),
        ({"postgresql"}, "database"),
    )

    category = "other"
    for group_names, mapped_category in category_rules:
        if normalized_groups.intersection(group_names):
            category = mapped_category
            break

    summary = (description or "Wazuh security alert")[:512]

    return SecurityEvent(
        source="wazuh",
        observed_at=observed_at,
        severity=_severity(level),
        rule_id=rule_id,
        rule_description=description[:512] if description else None,
        agent_id=agent_id,
        event_category=category,
        event_summary=summary,
    )
'''

relay_node = relay_functions[0]
relay_start = line_offset(relay_source, relay_node.lineno)
relay_end = line_offset(relay_source, relay_node.end_lineno + 1) if relay_node.end_lineno < len(relay_source.splitlines()) else len(relay_source)
relay_new = relay_source[:relay_start] + new_relay_function + "\n\n" + relay_source[relay_end:]
ast.parse(relay_new)
print("WAZUH_RELAY_TRANSFORM=PASS")


# ------------------------------------------------------------
# Prepare AI payload helper and replace only the event list.
# ------------------------------------------------------------
ai_path = root / "app/services/ai_analysis.py"
ai_source = ai_path.read_text(encoding="utf-8")
ai_tree = ast.parse(ai_source)

if "_ALLOWED_WAZUH_CATEGORIES" in ai_source or "_build_event_payload" in ai_source:
    raise RuntimeError("AI payload helper already exists; refusing duplicate edit")

analyze_functions = [
    node for node in ai_tree.body
    if isinstance(node, ast.AsyncFunctionDef) and node.name == "analyze_events"
]
if len(analyze_functions) != 1:
    raise RuntimeError(
        f"Expected one top-level async analyze_events, found {len(analyze_functions)}"
    )

helper = '''_ALLOWED_WAZUH_CATEGORIES = frozenset({
    "virtualization_management",
    "authentication",
    "remote_access",
    "privilege_escalation",
    "account_management",
    "database",
    "other",
})


def _build_event_payload(event) -> dict:
    """Build an explicit LLM allowlist payload from a validated event."""
    if event.source == "wazuh":
        if event.event_category not in _ALLOWED_WAZUH_CATEGORIES:
            raise AIAnalysisError("Invalid Wazuh event category")
        if (
            event.agent_name is not None
            or event.source_ip is not None
            or event.destination_ip is not None
        ):
            raise AIAnalysisError(
                "Wazuh event contains prohibited identity or IP fields"
            )

    return {
        "event_id": str(event.event_id),
        "observed_at": event.observed_at.isoformat(),
        "severity": event.severity,
        "rule_id": event.rule_id,
        "event_category": event.event_category,
        "event_summary": sanitize_event_summary(event.event_summary),
    }


'''

analyze_node = analyze_functions[0]
ai_insert_at = line_offset(ai_source, analyze_node.lineno)
ai_new = ai_source[:ai_insert_at] + helper + ai_source[ai_insert_at:]
ai_tree_new = ast.parse(ai_new)

# Find the exact list comprehension that builds the LLM event objects.
event_list_comprehensions = []
for node in ast.walk(ai_tree_new):
    if not isinstance(node, ast.ListComp) or not isinstance(node.elt, ast.Dict):
        continue
    keys = {
        key.value for key in node.elt.keys
        if isinstance(key, ast.Constant) and isinstance(key.value, str)
    }
    if {
        "event_id", "observed_at", "severity",
        "rule_id", "event_category", "event_summary"
    }.issubset(keys):
        event_list_comprehensions.append(node)

if len(event_list_comprehensions) != 1:
    raise RuntimeError(
        "Expected one six-field AI event payload list, found "
        f"{len(event_list_comprehensions)}"
    )

event_node = event_list_comprehensions[0]
ai_start = line_offset(ai_new, event_node.lineno, event_node.col_offset)
ai_end = line_offset(ai_new, event_node.end_lineno, event_node.end_col_offset)
ai_new = ai_new[:ai_start] + "[_build_event_payload(event) for event in request.events]" + ai_new[ai_end:]

ast.parse(ai_new)
print("AI_ANALYSIS_TRANSFORM=PASS")


# Both prepared files are now syntax-checked. Write only the two approved files.
relay_path.write_text(relay_new, encoding="utf-8")
print("WAZUH_RELAY_UPDATED=YES")

ai_path.write_text(ai_new, encoding="utf-8")
print("AI_ANALYSIS_UPDATED=YES")

print("EVENT_SANITIZER_CHANGED=NO")
print("SCHEMAS_CHANGED=NO")
print("API_ROUTES_CHANGED=NO")
PY

echo
echo "===== POST-EDIT SYNTAX CHECK ====="
venv/bin/python - <<'PY'
import ast
from pathlib import Path

for relative in (
    "app/services/wazuh_relay.py",
    "app/services/ai_analysis.py",
    "app/services/event_sanitizer.py",
):
    ast.parse(Path(relative).read_text(encoding="utf-8"))
    print(f"SYNTAX={relative}:PASS")
PY

echo
echo "===== RESULTING FILE HASHES ====="
sha256sum \
  app/services/wazuh_relay.py \
  app/services/event_sanitizer.py \
  app/services/ai_analysis.py

echo "SERVICE_RESTARTED=NO"
echo "NETWORK_REQUESTS=NO"
echo "DATABASE_ACCESSED=NO"
