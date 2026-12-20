# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 228 — Chapter 1: Unit Tests for the Reading Module
# Run on: LXC401
# Script 2 of chapter 1 in this part

cat > /usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py <<'PY'
import unittest
from unittest.mock import patch

import firewall_inspect_snapshot as snapshot


IP = "8.8.8.8"
FAMILY = "inet"
TABLE = "filter"
CHAIN = "input"
SET = "dynamic_block_v4"


def established_rule(handle=20):
    return {
        "rule": {
            "family": FAMILY,
            "table": TABLE,
            "chain": CHAIN,
            "handle": handle,
            "expr": [
                {
                    "match": {
                        "op": "in",
                        "left": {"ct": {"key": "state"}},
                        "right": ["established", "related"],
                    }
                },
                {"accept": None},
            ],
        }
    }


def dynamic_drop_rule(handle=10, position=None):
    return {
        "rule": {
            "family": FAMILY,
            "table": TABLE,
            "chain": CHAIN,
            "handle": handle,
            "comment": "ai-defense-dynamic-block",
            "expr": [
                {
                    "match": {
                        "op": "in",
                        "left": {
                            "payload": {
                                "protocol": "ip",
                                "field": "saddr",
                            }
                        },
                        "right": "@" + SET,
                    }
                },
                {"drop": None},
            ],
        }
    }


def base_items(set_present=False, target_present=False, expires=120,
               drop_present=False, drop_first=True):
    items = [
        {
            "chain": {
                "family": FAMILY,
                "table": TABLE,
                "name": CHAIN,
                "handle": 1,
                "type": "filter",
                "hook": "input",
                "prio": 0,
                "policy": "drop",
            }
        }
    ]

    if set_present:
        entry = {
            "family": FAMILY,
            "table": TABLE,
            "name": SET,
            "type": "ipv4_addr",
            "handle": 2,
            "flags": ["timeout"],
            "timeout": 900,
        }
        if target_present:
            entry["elem"] = [
                {"elem": {"val": IP, "expires": expires}}
            ]
        items.append({"set": entry})

    dynamic = dynamic_drop_rule()
    established = established_rule()

    if drop_present and drop_first:
        items.extend([dynamic, established])
    elif drop_present:
        items.extend([established, dynamic])
    else:
        items.append(established)

    return items


class TestFirewallInspectSnapshot(unittest.TestCase):
    def inspect_with_items(self, items):
        snapshot_data = {
            "items": items,
            "snapshot_id": "isolated-test-snapshot",
            "captured_at": "2026-12-19T00:00:00+00:00",
            "raw_sha256": "a" * 64,
        }
        with patch.object(
            snapshot, "_read_nft_ruleset_snapshot",
            return_value=snapshot_data,
        ):
            return snapshot.inspect_snapshot(IP)

    def test_set_absent_and_drop_absent(self):
        result = self.inspect_with_items(base_items())

        self.assertFalse(result["installed"])
        self.assertFalse(result["set_present"])
        self.assertFalse(result["rule_present"])
        self.assertFalse(result["membership"])
        self.assertIsNone(result["remaining_seconds"])
        self.assertIsNone(result["effective_blocked"])
        self.assertFalse(result["mutated"])

    def test_set_present_and_drop_present(self):
        result = self.inspect_with_items(
            base_items(
                set_present=True,
                target_present=True,
                drop_present=True,
            )
        )

        self.assertTrue(result["installed"])
        self.assertTrue(result["set_present"])
        self.assertTrue(result["rule_present"])
        self.assertTrue(result["membership"])
        self.assertEqual(result["remaining_seconds"], 120)
        self.assertEqual(result["rule_handle"], 10)
        self.assertLess(
            result["rule_ruleset_array_position"],
            result["established_ruleset_array_position"],
        )
        self.assertIsNone(result["effective_blocked"])
        self.assertFalse(result["mutated"])

    def test_set_present_without_target_membership(self):
        result = self.inspect_with_items(
            base_items(
                set_present=True,
                drop_present=True,
            )
        )

        self.assertTrue(result["installed"])
        self.assertFalse(result["membership"])
        self.assertIsNone(result["remaining_seconds"])

    def test_expired_element_is_reported_with_zero_seconds(self):
        result = self.inspect_with_items(
            base_items(
                set_present=True,
                target_present=True,
                expires=0,
                drop_present=True,
            )
        )

        self.assertTrue(result["membership"])
        self.assertEqual(result["remaining_seconds"], 0)

    def test_drop_rule_after_established_is_rejected(self):
        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_rule_order_invalid",
        ):
            self.inspect_with_items(
                base_items(
                    set_present=True,
                    drop_present=True,
                    drop_first=False,
                )
            )

    def test_incomplete_set_installation_is_rejected(self):
        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_installation_incomplete",
        ):
            self.inspect_with_items(
                base_items(set_present=True, drop_present=False)
            )

    def test_incomplete_rule_installation_is_rejected(self):
        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_installation_incomplete",
        ):
            self.inspect_with_items(
                base_items(set_present=False, drop_present=True)
            )

    def test_duplicate_set_is_rejected(self):
        items = base_items(set_present=True, drop_present=True)
        duplicate = dict(items[1]["set"])
        duplicate["handle"] = 3
        items.insert(2, {"set": duplicate})

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_set_ambiguous",
        ):
            self.inspect_with_items(items)

    def test_invalid_set_attributes_are_rejected(self):
        items = base_items(set_present=True, drop_present=True)
        items[1]["set"]["flags"] = []

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_set_invalid",
        ):
            self.inspect_with_items(items)

    def test_invalid_element_expiry_is_rejected(self):
        items = base_items(
            set_present=True,
            target_present=True,
            drop_present=True,
        )
        items[1]["set"]["elem"][0]["elem"]["expires"] = -1

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_expiry_invalid",
        ):
            self.inspect_with_items(items)

    def test_duplicate_input_chain_is_rejected(self):
        items = base_items()
        duplicate = dict(items[0]["chain"])
        duplicate["handle"] = 2
        items.insert(1, {"chain": duplicate})

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_chain_ambiguous",
        ):
            self.inspect_with_items(items)

    def test_invalid_chain_policy_is_rejected(self):
        items = base_items()
        items[0]["chain"]["policy"] = "accept"

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_chain_invalid",
        ):
            self.inspect_with_items(items)

    def test_invalid_dynamic_drop_expression_is_rejected(self):
        items = base_items(
            set_present=True,
            drop_present=True,
        )
        items[2]["rule"]["expr"][1] = {"accept": None}

        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_dynamic_rule_invalid",
        ):
            self.inspect_with_items(items)

    def test_invalid_target_is_rejected_before_snapshot_read(self):
        with patch.object(
            snapshot, "_read_nft_ruleset_snapshot"
        ) as reader:
            with self.assertRaises(snapshot.FirewallError):
                snapshot.inspect_snapshot("192.168.0.1")
            reader.assert_not_called()

    def test_snapshot_command_failure_is_propagated(self):
        with patch.object(
            snapshot,
            "_read_nft_ruleset_snapshot",
            side_effect=snapshot.FirewallError(
                "nft_snapshot_command_rejected"
            ),
        ):
            with self.assertRaisesRegex(
                snapshot.FirewallError,
                "nft_snapshot_command_rejected",
            ):
                snapshot.inspect_snapshot(IP)


if __name__ == "__main__":
    unittest.main()
PY
