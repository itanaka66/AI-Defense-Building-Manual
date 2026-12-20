# AI Autonomous Cyber Defense System Build Manual
# Volume 5, Part 228 — Chapter 1: Unit Tests for the Reading Module
# Run on: LXC401
# Script 4 of chapter 1 in this part

python3 -c 'from pathlib import Path; p=Path("/usr/local/libexec/firewall-executor-test/test_firewall_inspect_snapshot.py"); s=p.read_text(); s=s.replace("""    def test_incomplete_rule_installation_is_rejected(self):
        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_installation_incomplete",
        ):
            self.inspect_with_items(
                base_items(set_present=False, drop_present=True)
            )
""", """    def test_drop_rule_with_missing_set_reference_is_rejected(self):
        with self.assertRaisesRegex(
            snapshot.FirewallError,
            "nft_snapshot_set_reference_invalid",
        ):
            self.inspect_with_items(
                base_items(set_present=False, drop_present=True)
            )
"""); s=s.replace("""            "nft_snapshot_set_ambiguous",
""", """            "nft_snapshot_set_identity_ambiguous",
"""); assert "def test_drop_rule_with_missing_set_reference_is_rejected" in s; assert s.count("nft_snapshot_set_identity_ambiguous") == 1; p.write_text(s)'
