# Run on: ai-defense-manager VM
# Run as: root
# Purpose: normalize a token with invalid encoding to a relay error
# Changes: only the shadow's wazuh_relay.py

/opt/ai-defense-manager/venv/bin/python -c 'from pathlib import Path; p=Path("/var/tmp/ai-defense-manager-shadow/app/services/wazuh_relay.py"); s=p.read_text(); old="    except OSError as exc:\n        raise WazuhRelayError(\"Unable to read Relay credentials\") from exc\n"; new="    except (OSError, UnicodeError) as exc:\n        raise WazuhRelayError(\"Unable to read Relay credentials\") from exc\n"; assert s.count(old)==1, "対象箇所が一意に見つかりません"; p.write_text(s.replace(old,new,1)); print("UPDATED:", p)'
