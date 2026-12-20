# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 258 — Chapter 2: Changing the Three Files
# Run on: VM 230
# Script 1 of chapter 2 in this part

cd /opt/ai-defense-manager && ./venv/bin/python - <<'PY'
from pathlib import Path
import ast

changes = {
    "app/services/ai_analysis.py": [
        (
            """For temporary_block_ip, require at least two distinct evidence_event_ids,
a globally routable target_ip, ttl_seconds between 1 and 900,
and requires_human_approval=true.""",
            """For temporary_block_ip, require at least two distinct evidence_event_ids,
set target_ip to null (the server derives it from verified evidence),
set ttl_seconds between 1 and 900,
and requires_human_approval=true."""
        ),
    ],
    "app/schemas/analysis_proposal.py": [
        (
            '''            if self.target_ip is None:
                raise ValueError("target_ip is required for block proposals")

            if self.ttl_seconds is None:''',
            '''            if self.ttl_seconds is None:'''
        ),
        (
            '''            address = ip_address(self.target_ip)

            if not address.is_global:
                raise ValueError("only globally routable IP addresses may be proposed for blocking")''',
            '''            if self.target_ip is not None:
                address = ip_address(self.target_ip)
                if not address.is_global:
                    raise ValueError("only globally routable IP addresses may be proposed for blocking")'''
        ),
    ],
    "app/agents/defense_policy.py": [
        (
            '''            target_ip = str(ip_address(proposal.target_ip))
            matching_source_ip_count = sum(
                event.source_ip is not None
                and str(ip_address(event.source_ip)) == target_ip
                for event in evidence_events
            )
            if matching_source_ip_count < 2:
                return DefensePolicyDecision(
                    False,
                    "IP blocking requires at least two evidence events from the target source IP",
                )''',
            '''            source_ip_counts: dict[str, int] = {}
            for event in evidence_events:
                if event.source_ip is None:
                    continue
                address = ip_address(event.source_ip)
                if address.is_global:
                    normalized_ip = str(address)
                    source_ip_counts[normalized_ip] = (
                        source_ip_counts.get(normalized_ip, 0) + 1
                    )

            eligible_targets = sorted(
                address
                for address, count in source_ip_counts.items()
                if count >= 2
            )
            if not eligible_targets:
                return DefensePolicyDecision(
                    False,
                    "IP blocking requires at least two evidence events from the same globally routable source IP (target source IP)",
                )
            if len(eligible_targets) != 1:
                return DefensePolicyDecision(
                    False,
                    "IP blocking rejected because evidence contains multiple eligible source IP candidates",
                )

            target_ip = eligible_targets[0]
            if proposal.target_ip is not None:
                proposed_target_ip = str(ip_address(proposal.target_ip))
                if proposed_target_ip != target_ip:
                    return DefensePolicyDecision(
                        False,
                        "proposed target IP does not match the uniquely derived target source IP",
                    )
        else:
            target_ip = None'''
        ),
        (
            '''                target_ip=proposal.target_ip,
                ttl_seconds=proposal.ttl_seconds,''',
            '''                target_ip=target_ip,
                ttl_seconds=proposal.ttl_seconds,''',
        ),
    ],
}

for filename, replacements in changes.items():
    path = Path(filename)
    original = path.read_text()
    updated = original
    for old, new in replacements:
        count = updated.count(old)
        if count != 1:
            raise SystemExit(
                f"ABORT: {filename}: expected one match, found {count}"
            )
        updated = updated.replace(old, new, 1)
    path.write_text(updated)
    print(f"UPDATED: {filename}")

for filename in changes:
    ast.parse(Path(filename).read_text(), filename=filename)
print("AST_PARSE_PASS")
PY
