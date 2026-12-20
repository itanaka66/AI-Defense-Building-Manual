# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 1: Enforcing HTTPS
# Section: 1.1 Requiring HTTPS in the Settings
# Run on: VM 230
# Script 2 of chapter 1 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add a settings check requiring HTTPS for the shadow's Wazuh relay URL
# Changes: only the shadow's config.py

/opt/ai-defense-manager/venv/bin/python - <<'PY'
from pathlib import Path

path = Path("/var/tmp/ai-defense-manager-shadow/app/core/config.py")
source = path.read_text(encoding="utf-8")

old_import = "from pydantic import Field, HttpUrl\n"
new_import = "from pydantic import Field, HttpUrl, model_validator\n"

old_end = "\n\nsettings = Settings()\n"
new_end = """
    @model_validator(mode="after")
    def validate_wazuh_relay_https(self):
        if self.wazuh_relay_base_url.scheme != "https":
            raise ValueError("Wazuh Relay URL must use HTTPS")
        return self


settings = Settings()
"""

if source.count(old_import) != 1:
    raise SystemExit("Unexpected import section; no changes made")

if source.count(old_end) != 1:
    raise SystemExit("Unexpected file ending; no changes made")

updated = source.replace(old_import, new_import, 1)
updated = updated.replace(old_end, new_end, 1)

path.write_text(updated, encoding="utf-8")
print("UPDATED:", path)
PY
