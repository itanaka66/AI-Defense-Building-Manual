# AI Autonomous Cyber Defense System Build Manual
# Volume 4, Part 131 — Chapter 4: Fixing Dependency Monitoring Too
# Run on: VM 230
# Script 1 of chapter 4 in this part

# Run on: ai-defense-manager VM
# Run as: root
# Purpose: add HTTPS checks and UTF-8 error handling to the shadow's dependency monitoring
# Changes: only the shadow's dependency_monitor.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/app/services/dependency_monitor.py"); s=p.read_text(); old="async def check_wazuh_relay() -> dict:\n    started = time.monotonic()\n    ca_file = Path(settings.wazuh_relay_ca_file)"; new="async def check_wazuh_relay() -> dict:\n    started = time.monotonic()\n    if settings.wazuh_relay_base_url.scheme != \"https\":\n        return _result(\"unavailable\", \"insecure_url\", started)\n\n    ca_file = Path(settings.wazuh_relay_ca_file)"; assert s.count(old)==1; s=s.replace(old,new); old2="    except OSError:\n        return _result(\"unavailable\", \"credentials_unavailable\", started)\n\n    if not token or len(token) > 512:"; new2="    except (OSError, UnicodeError):\n        return _result(\"unavailable\", \"credentials_unavailable\", started)\n\n    if not token or len(token) > 512:"; assert s.count(old2)==1; s=s.replace(old2,new2); p.write_text(s)'
