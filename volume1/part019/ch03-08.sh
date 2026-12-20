# AI Autonomous Cyber Defense System Build Manual
# Volume 1, Part 19 — Chapter 3: Protecting the Contents of Categories and Summaries
# Section: 3.5 Fixing the Categories
# Run on: ai-defense-manager VM 230 (root)
# Script 8 of chapter 3 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path

path = Path("app/services/wazuh_relay.py")
text = path.read_text(encoding="utf-8")

old = '''    category = (decoder or location or "wazuh")[:64]
    summary = (description or "Wazuh security alert")[:512]
'''

new = '''    raw_category = (decoder or location or "").strip().lower()
    category_map = {
        "pvedaemon": "virtualization_management",
        "pam": "authentication",
        "sshd": "remote_access",
        "useradd": "account_management",
        "open-userdel": "account_management",
    }
    category = category_map.get(raw_category, "other")
    summary = (description or "Wazuh security alert")[:512]
'''

if old not in text:
    raise SystemExit("PATCH_ABORTED: expected source block not found")

path.write_text(text.replace(old, new, 1), encoding="utf-8")
print("WAZUH_CATEGORY_ALLOWLIST_PATCH: OK")
PY
