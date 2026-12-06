journalctl -u wazuh-collector.service --since "2026-11-21 12:45:00 UTC" --no-pager | grep -Ei 'starting|connected|insert|duplicate|error|exception|rotation|warning' | tail -60
